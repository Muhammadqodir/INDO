<?php

namespace Tests\Feature\Api;

use App\Models\Camera;
use App\Models\Project;
use App\Models\Setting;
use App\Models\User;
use App\Services\Ezviz\EzvizClient;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProjectCameraTest extends TestCase
{
    use RefreshDatabase;

    private const AREA = 'https://iusopen.ezvizlife.com';

    protected function setUp(): void
    {
        parent::setUp();
        Setting::put(EzvizClient::KEY, 'goodkey');
        Setting::put(EzvizClient::SECRET, 'goodsecret');
        Http::fake(function (Request $request) {
            return match (parse_url($request->url(), PHP_URL_PATH)) {
                '/api/lapp/token/get' => Http::response(['code' => '200', 'data' => ['accessToken' => 'at', 'expireTime' => now()->addDays(7)->getTimestampMs(), 'areaDomain' => self::AREA]]),
                '/api/lapp/device/list' => Http::response(['code' => '200', 'data' => [
                    ['deviceSerial' => 'BE4721983', 'deviceName' => 'Hovli', 'status' => 1],
                    ['deviceSerial' => 'BE4720476', 'deviceName' => 'Orqa', 'status' => 0],
                ], 'page' => ['total' => 2]]),
                '/api/lapp/device/info' => Http::response(['code' => '200', 'data' => ['deviceSerial' => $request['deviceSerial'], 'status' => 1]]),
                '/api/lapp/v2/live/address/get' => Http::response(['code' => '200', 'data' => ['url' => 'https://hls/live.m3u8', 'expireTime' => '2026-12-10 12:00:00']]),
                '/api/lapp/device/capture' => Http::response(['code' => '200', 'data' => ['picUrl' => 'https://pics.example/snap.jpg']]),
                '/snap.jpg' => Http::response('JPEGDATA'),
                default => Http::response(['code' => '200', 'data' => []]),
            };
        });
    }

    public function test_manager_links_camera_to_project_and_client_watches_only_their_own(): void
    {
        $client = User::factory()->client()->create();
        $mine = Project::factory()->for_clients($client)->create();
        Project::factory()->create();
        Sanctum::actingAs(User::factory()->manager()->create());

        $this->putJson('/api/v1/cameras/BE4721983', ['project_id' => $mine->id, 'name' => 'Hovli — kirish'])
            ->assertOk()->assertJsonPath('data.project_id', $mine->id)->assertJsonPath('data.name', 'Hovli — kirish');
        Camera::create(['serial' => 'BE4720476', 'name' => 'Orqa hovli']);

        $this->getJson('/api/v1/cameras')->assertOk()
            ->assertJsonPath('data.0.project_id', $mine->id)
            ->assertJsonPath('data.0.project_name', $mine->name)
            ->assertJsonPath('data.1.project_id', null);
        $this->assertTrue(Camera::where('serial', 'BE4721983')->first()->is_online);

        Sanctum::actingAs($client);
        $this->getJson("/api/v1/projects/{$mine->id}/cameras")->assertOk()
            ->assertJsonCount(1, 'data')->assertJsonPath('data.0.is_online', true);
        $this->getJson('/api/v1/cameras/BE4721983/live')->assertOk()->assertJsonPath('url', 'https://hls/live.m3u8');
        $this->postJson('/api/v1/cameras/BE4721983/capture')->assertOk();
        $this->getJson('/api/v1/cameras/BE4720476/live')->assertForbidden();
        $this->postJson('/api/v1/cameras/BE4721983/ptz', ['action' => 'start', 'direction' => 0])->assertForbidden();
        $this->getJson('/api/v1/cameras/player-token')->assertForbidden();

        config(['indo.ezviz.share_player_token' => true]);
        $this->getJson('/api/v1/cameras/player-token')->assertOk();
    }

    public function test_daily_snapshots_and_offline_notification(): void
    {
        Storage::fake();
        $client = User::factory()->client()->create();
        $project = Project::factory()->for_clients($client)->create();
        Camera::create(['serial' => 'BE4721983', 'project_id' => $project->id, 'is_online' => true]);
        Camera::create(['serial' => 'BE4720476', 'project_id' => $project->id, 'name' => 'Orqa hovli', 'is_online' => true]);

        $this->artisan('indo:camera-snapshots')->assertSuccessful();
        $this->assertDatabaseCount('camera_snapshots', 2);

        $this->artisan('indo:camera-status')->assertSuccessful();
        $this->assertFalse(Camera::where('serial', 'BE4720476')->first()->is_online);
        $this->assertSame('camera_offline', $client->notifications()->sole()->data['kind']);

        Sanctum::actingAs($client);
        $this->getJson('/api/v1/cameras/BE4721983/snapshots')->assertOk()->assertJsonCount(1, 'data');
        $this->getJson("/api/v1/projects/{$project->id}")->assertJsonCount(2, 'cameras');
    }
}
