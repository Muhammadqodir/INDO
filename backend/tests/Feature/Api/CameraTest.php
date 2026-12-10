<?php

namespace Tests\Feature\Api;

use App\Models\Setting;
use App\Models\User;
use App\Services\Ezviz\EzvizClient;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class CameraTest extends TestCase
{
    use RefreshDatabase;

    private const AREA = 'https://iusopen.ezvizlife.com';

    private User $manager;

    protected function setUp(): void
    {
        parent::setUp();

        config(['indo.ezviz.app_key' => null, 'indo.ezviz.app_secret' => null]);
        $this->manager = User::factory()->manager()->create();
    }

    /**
     * @param  array<string, mixed>  $routes  path => response body
     */
    private function fakeEzviz(array $routes = []): void
    {
        Http::fake(function (Request $request) use ($routes) {
            $path = parse_url($request->url(), PHP_URL_PATH);
            if ($path === '/api/lapp/token/get') {
                return $request['appKey'] === 'goodkey'
                    ? Http::response(['code' => '200', 'msg' => 'ok', 'data' => [
                        'accessToken' => 'at.token', 'expireTime' => now()->addDays(7)->getTimestampMs(), 'areaDomain' => self::AREA,
                    ]])
                    : Http::response(['code' => '10017', 'msg' => "AppKey doesn't exist"]);
            }

            return Http::response($routes[$path] ?? ['code' => '200', 'msg' => 'ok', 'data' => []]);
        });
    }

    private function configure(): void
    {
        Setting::put(EzvizClient::KEY, 'goodkey');
        Setting::put(EzvizClient::SECRET, 'goodsecret');
    }

    public function test_admin_saves_keys_which_are_verified_encrypted_and_never_returned(): void
    {
        Sanctum::actingAs($this->manager);
        $this->fakeEzviz();

        $this->getJson('/api/v1/ezviz/settings')->assertOk()->assertJsonPath('configured', false);

        $this->putJson('/api/v1/ezviz/settings', ['app_key' => 'badkey', 'app_secret' => 'secret1'])
            ->assertUnprocessable()
            ->assertJsonPath('ezviz_code', '10017');
        $this->assertNull(Setting::get(EzvizClient::KEY));

        $this->putJson('/api/v1/ezviz/settings', ['app_key' => 'goodkey', 'app_secret' => 'goodsecret'])
            ->assertOk()
            ->assertJsonPath('configured', true)
            ->assertJsonPath('source', 'settings')
            ->assertJsonPath('area_domain', self::AREA)
            ->assertJsonMissingPath('app_secret');

        $this->assertSame('goodsecret', Setting::get(EzvizClient::SECRET));
        $raw = DB::table('settings')->where('key', EzvizClient::SECRET)->value('value');
        $this->assertStringNotContainsString('goodsecret', $raw);

        $this->getJson('/api/v1/ezviz/settings')
            ->assertOk()
            ->assertJsonPath('configured', true)
            ->assertJsonPath('app_key', 'good…dkey');
    }

    public function test_clients_cannot_manage_cameras_or_keys(): void
    {
        Sanctum::actingAs(User::factory()->client()->create());
        $this->fakeEzviz();

        $this->getJson('/api/v1/cameras')->assertForbidden();
        $this->getJson('/api/v1/ezviz/settings')->assertForbidden();
        $this->putJson('/api/v1/ezviz/settings', ['app_key' => 'goodkey', 'app_secret' => 'x'])->assertForbidden();
        Http::assertNothingSent();
    }

    public function test_guests_are_rejected(): void
    {
        $this->getJson('/api/v1/cameras')->assertUnauthorized();
    }

    public function test_cameras_need_keys_first(): void
    {
        Sanctum::actingAs($this->manager);
        $this->fakeEzviz();

        $this->getJson('/api/v1/cameras')
            ->assertStatus(409)
            ->assertJsonPath('ezviz_code', 'not_configured');
    }

    public function test_lists_cameras_through_area_domain_with_cached_token(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $this->fakeEzviz(['/api/lapp/device/list' => [
            'code' => '200', 'data' => [['deviceSerial' => 'BC0000001', 'deviceName' => 'Block A', 'status' => 1]],
            'page' => ['total' => 1, 'page' => 0, 'size' => 50],
        ]]);

        $this->getJson('/api/v1/cameras')->assertOk()->assertJsonPath('data.0.deviceName', 'Block A');
        $this->getJson('/api/v1/cameras')->assertOk();

        Http::assertSentCount(3); // one token fetch, two lists
        Http::assertSent(fn (Request $r) => $r->url() === self::AREA.'/api/lapp/device/list'
            && $r['accessToken'] === 'at.token');
    }

    public function test_adds_camera_keeps_code_and_tolerates_already_added(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $this->fakeEzviz(['/api/lapp/device/add' => ['code' => '20017', 'msg' => 'already added']]);

        $this->postJson('/api/v1/cameras', ['serial' => ' bc0000001 ', 'validate_code' => 'abcdef', 'name' => 'Block A'])
            ->assertCreated()
            ->assertJsonPath('data.deviceSerial', 'BC0000001');

        $this->assertSame('ABCDEF', Setting::get('ezviz.code.BC0000001'));
        Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/device/name/update') && $r['deviceName'] === 'Block A');
    }

    public function test_ezviz_errors_pass_through_with_their_code(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $this->fakeEzviz(['/api/lapp/device/add' => ['code' => '20013', 'msg' => 'The device has been added by another person.']]);

        $this->postJson('/api/v1/cameras', ['serial' => 'BC0000001', 'validate_code' => 'ABCDEF'])
            ->assertUnprocessable()
            ->assertJsonPath('ezviz_code', '20013');
        $this->assertNull(Setting::get('ezviz.code.BC0000001'));
    }

    public function test_live_url_requests_h265(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $this->fakeEzviz(['/api/lapp/v2/live/address/get' => [
            'code' => '200', 'data' => ['url' => 'https://stream.example/live.m3u8', 'expireTime' => '2026-12-09 12:00:00'],
        ]]);

        $this->getJson('/api/v1/cameras/BC0000001/live?channel=2&quality=1')
            ->assertOk()
            ->assertJsonPath('url', 'https://stream.example/live.m3u8');

        Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/live/address/get')
            && (string) $r['supportH265'] === '1' && (string) $r['channelNo'] === '2'
            && (string) $r['quality'] === '1' && (string) $r['protocol'] === '2');
    }

    public function test_ptz_start_and_stop(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $this->fakeEzviz();

        $this->postJson('/api/v1/cameras/BC0000001/ptz', ['action' => 'start', 'channel' => 2, 'direction' => 3, 'speed' => 2])->assertOk();
        $this->postJson('/api/v1/cameras/BC0000001/ptz', ['action' => 'stop', 'channel' => 2, 'direction' => 3])->assertOk();
        $this->postJson('/api/v1/cameras/BC0000001/ptz', ['action' => 'start'])->assertUnprocessable();

        Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/ptz/start') && (string) $r['direction'] === '3' && (string) $r['speed'] === '2');
        Http::assertSent(fn (Request $r) => str_ends_with($r->url(), '/ptz/stop') && ! isset($r['speed']));
    }

    public function test_expired_token_is_refreshed_once(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $calls = 0;
        Http::fake(function (Request $request) use (&$calls) {
            if (str_ends_with($request->url(), '/token/get')) {
                return Http::response(['code' => '200', 'data' => [
                    'accessToken' => 'at.'.(++$calls), 'expireTime' => now()->addDays(7)->getTimestampMs(), 'areaDomain' => self::AREA,
                ]]);
            }

            return $request['accessToken'] === 'at.1'
                ? Http::response(['code' => '10002', 'msg' => 'accessToken expired'])
                : Http::response(['code' => '200', 'data' => []]);
        });

        $this->getJson('/api/v1/cameras')->assertOk();
        $this->assertSame(2, $calls);
    }

    public function test_player_token_is_returned_to_managers(): void
    {
        Sanctum::actingAs($this->manager);
        $this->configure();
        $this->fakeEzviz();

        $this->getJson('/api/v1/cameras/player-token')
            ->assertOk()
            ->assertJsonPath('access_token', 'at.token')
            ->assertJsonPath('area_domain', self::AREA);
    }

    public function test_camera_lab_origin_is_always_allowed(): void
    {
        // Production sets CORS_ALLOWED_ORIGINS to app.indo.uz only; Camera Lab is added in code.
        $this->assertContains('https://camera.indo.uz', config('cors.allowed_origins'));
    }

    public function test_region_is_detected_when_the_key_only_exists_in_one(): void
    {
        Sanctum::actingAs($this->manager);
        $tokenHosts = [];
        Http::fake(function (Request $request) use (&$tokenHosts) {
            $host = parse_url($request->url(), PHP_URL_HOST);
            if (str_ends_with($request->url(), '/token/get')) {
                $tokenHosts[] = $host;

                return $host === 'iusopen.ezvizlife.com'
                    ? Http::response(['code' => '200', 'data' => [
                        'accessToken' => 'at.us', 'expireTime' => now()->addDays(7)->getTimestampMs(), 'areaDomain' => self::AREA,
                    ]])
                    : Http::response(['code' => '10017', 'msg' => "AppKey doesn't exist"]);
            }

            return Http::response(['code' => '200', 'data' => []]);
        });

        $this->putJson('/api/v1/ezviz/settings', ['app_key' => 'uskey', 'app_secret' => 'ussecret'])
            ->assertOk()
            ->assertJsonPath('region', 'us');
        $this->assertSame(['open.ezvizlife.com', 'iusopen.ezvizlife.com'], $tokenHosts);
        $this->assertSame('us', Setting::get(EzvizClient::REGION));

        // A wrong explicit region is reported, not silently changed.
        $this->putJson('/api/v1/ezviz/settings', ['app_key' => 'uskey', 'app_secret' => 'ussecret', 'region' => 'eu'])
            ->assertUnprocessable()
            ->assertJsonPath('ezviz_code', '10017');
        $this->assertSame('us', Setting::get(EzvizClient::REGION));

        // Later token refreshes go to the stored region.
        $tokenHosts = [];
        cache()->flush();
        $this->getJson('/api/v1/cameras')->assertOk();
        $this->assertSame(['iusopen.ezvizlife.com'], $tokenHosts);
    }
}
