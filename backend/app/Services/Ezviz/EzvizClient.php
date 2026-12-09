<?php

namespace App\Services\Ezviz;

use App\Models\Setting;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;

/**
 * EZVIZ Open Platform (international) HTTP API.
 *
 * The AppKey/AppSecret stay on this server (settings table, or EZVIZ_APP_KEY /
 * EZVIZ_APP_SECRET env). The access token (7 days) is cached; every call goes
 * to the `areaDomain` the token endpoint returns. Success is `code == "200"`.
 */
class EzvizClient
{
    public const KEY = 'ezviz.app_key';

    public const SECRET = 'ezviz.app_secret';

    public const REGION = 'ezviz.region';

    /**
     * Token endpoints per region. An AppKey only exists in the region its EZVIZ
     * account was registered in (elsewhere EZVIZ answers 10017).
     */
    public const REGIONS = [
        'global' => 'https://open.ezvizlife.com',
        'us' => 'https://iusopen.ezvizlife.com',
        'eu' => 'https://ieuopen.ezvizlife.com',
        'sg' => 'https://isgpopen.ezvizlife.com',
        'in' => 'https://iindiaopen.ezvizlife.com',
        'sa' => 'https://isaopen.ezvizlife.com',
    ];

    /** @return array{app_key: ?string, app_secret: ?string, region: ?string, source: ?string} */
    public function credentials(): array
    {
        $key = Setting::get(self::KEY);
        $secret = Setting::get(self::SECRET);
        if ($key && $secret) {
            return ['app_key' => $key, 'app_secret' => $secret, 'region' => Setting::get(self::REGION, 'global'), 'source' => 'settings'];
        }

        $key = config('indo.ezviz.app_key');
        $secret = config('indo.ezviz.app_secret');

        return $key && $secret
            ? ['app_key' => $key, 'app_secret' => $secret, 'region' => config('indo.ezviz.region'), 'source' => 'env']
            : ['app_key' => null, 'app_secret' => null, 'region' => null, 'source' => null];
    }

    public function configured(): bool
    {
        return $this->credentials()['source'] !== null;
    }

    /**
     * Checks a key pair against EZVIZ and caches the resulting token. Without a
     * region, every region is tried until one knows the AppKey.
     *
     * @return array{access_token: string, area_domain: string, expires_at: int, region: string}
     */
    public function verify(string $appKey, string $appSecret, ?string $region = null): array
    {
        $regions = $region ? [$region] : array_keys(self::REGIONS);
        $notFound = null;
        foreach ($regions as $id) {
            try {
                return [...$this->fetchToken($appKey, $appSecret, $id), 'region' => $id];
            } catch (EzvizException $e) {
                if ($e->ezvizCode !== '10017') { // 10017: AppKey doesn't exist (in this region)
                    throw $e;
                }
                $notFound = $e;
            }
        }

        throw $notFound;
    }

    /** @return array{access_token: string, area_domain: string, expires_at: int} */
    public function token(bool $fresh = false): array
    {
        ['app_key' => $key, 'app_secret' => $secret, 'region' => $region] = $this->credentials();
        if (! $key || ! $secret) {
            throw new EzvizException('not_configured', __('messages.ezviz.not_configured'), 409);
        }

        $cacheKey = $this->cacheKey($key);
        if (! $fresh && ($cached = Cache::get($cacheKey)) && $cached['expires_at'] > now()->addHour()->getTimestampMs()) {
            return $cached;
        }

        return $this->fetchToken($key, $secret, $region);
    }

    public function forgetToken(string $appKey): void
    {
        Cache::forget($this->cacheKey($appKey));
    }

    /**
     * Authenticated call; re-fetches the token once if EZVIZ says it expired (10002).
     *
     * @param  array<string, scalar|null>  $params
     * @return array<string, mixed> the whole EZVIZ response (`code`, `msg`, `data`, `page`)
     */
    public function call(string $path, array $params = []): array
    {
        $token = $this->token();
        try {
            return $this->post($token['area_domain'], $path, ['accessToken' => $token['access_token'], ...$params]);
        } catch (EzvizException $e) {
            if ($e->ezvizCode !== '10002') {
                throw $e;
            }
            $token = $this->token(fresh: true);

            return $this->post($token['area_domain'], $path, ['accessToken' => $token['access_token'], ...$params]);
        }
    }

    /** @return array{access_token: string, area_domain: string, expires_at: int} */
    private function fetchToken(string $appKey, string $appSecret, ?string $region): array
    {
        $host = self::REGIONS[$region] ?? self::REGIONS['global'];
        $json = $this->post($host, '/api/lapp/token/get', [
            'appKey' => $appKey,
            'appSecret' => $appSecret,
        ]);
        $data = $json['data'] ?? [];
        $token = [
            'access_token' => (string) $data['accessToken'],
            'area_domain' => rtrim((string) ($data['areaDomain'] ?? $host), '/'),
            'expires_at' => (int) ($data['expireTime'] ?? now()->addDays(7)->getTimestampMs()),
        ];
        Cache::put($this->cacheKey($appKey), $token, now()->addDays(6));

        return $token;
    }

    /**
     * @param  array<string, scalar|null>  $params
     * @return array<string, mixed>
     */
    private function post(string $host, string $path, array $params): array
    {
        try {
            $response = Http::asForm()
                ->timeout(30)
                ->post($host.$path, array_filter($params, fn ($v) => $v !== null));
        } catch (ConnectionException $e) {
            throw new EzvizException('network', __('messages.ezviz.unreachable'), 502);
        }

        $json = $response->json();
        if (! is_array($json)) {
            throw new EzvizException('http_'.$response->status(), __('messages.ezviz.unreachable'), 502);
        }

        $code = (string) ($json['code'] ?? $json['meta']['code'] ?? '');
        if ($code !== '200') {
            throw new EzvizException($code, (string) ($json['msg'] ?? $json['meta']['message'] ?? 'EZVIZ error'));
        }

        return $json;
    }

    private function cacheKey(string $appKey): string
    {
        return 'ezviz.token.'.sha1($appKey);
    }
}
