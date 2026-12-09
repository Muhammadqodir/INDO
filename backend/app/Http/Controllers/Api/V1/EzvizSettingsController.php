<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Cameras\UpdateEzvizSettingsRequest;
use App\Models\Setting;
use App\Services\Ezviz\EzvizClient;
use Illuminate\Http\JsonResponse;

/**
 * The EZVIZ Open Platform keys. The secret is write-only: it is stored
 * encrypted and never returned.
 */
class EzvizSettingsController extends Controller
{
    public function show(EzvizClient $ezviz): JsonResponse
    {
        return response()->json($this->state($ezviz));
    }

    /**
     * Verifies the pair with EZVIZ before saving it (and finds its region).
     */
    public function update(UpdateEzvizSettingsRequest $request, EzvizClient $ezviz): JsonResponse
    {
        $key = $request->validated('app_key');
        $secret = $request->validated('app_secret');
        $token = $ezviz->verify($key, $secret, $request->validated('region'));

        Setting::put(EzvizClient::KEY, $key);
        Setting::put(EzvizClient::SECRET, $secret);
        Setting::put(EzvizClient::REGION, $token['region']);

        return response()->json([...$this->state($ezviz), 'area_domain' => $token['area_domain']]);
    }

    public function destroy(EzvizClient $ezviz): JsonResponse
    {
        if ($key = Setting::get(EzvizClient::KEY)) {
            $ezviz->forgetToken($key);
        }
        Setting::forget(EzvizClient::KEY);
        Setting::forget(EzvizClient::SECRET);
        Setting::forget(EzvizClient::REGION);

        return response()->json($this->state($ezviz));
    }

    /**
     * @return array{configured: bool, source: ?string, app_key: ?string, region: ?string, regions: list<string>}
     */
    private function state(EzvizClient $ezviz): array
    {
        $credentials = $ezviz->credentials();
        $key = $credentials['app_key'];

        return [
            'configured' => $credentials['source'] !== null,
            'source' => $credentials['source'],
            'app_key' => $key ? substr($key, 0, 4).'…'.substr($key, -4) : null,
            'region' => $credentials['region'],
            'regions' => array_keys(EzvizClient::REGIONS),
        ];
    }
}
