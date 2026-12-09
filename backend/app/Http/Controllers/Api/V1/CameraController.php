<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Cameras\CaptureRequest;
use App\Http\Requests\Cameras\EncryptionRequest;
use App\Http\Requests\Cameras\LiveStreamRequest;
use App\Http\Requests\Cameras\PtzRequest;
use App\Http\Requests\Cameras\StoreCameraRequest;
use App\Http\Requests\Cameras\UpdateCameraRequest;
use App\Models\Setting;
use App\Services\Ezviz\EzvizClient;
use App\Services\Ezviz\EzvizException;
use Illuminate\Http\JsonResponse;

/**
 * EZVIZ site cameras, proxied through the EZVIZ Open Platform so the
 * AppSecret never leaves the server. Camera payloads are EZVIZ's own fields
 * (deviceSerial, deviceName, status, isEncrypt, …). Admins only for now.
 */
class CameraController extends Controller
{
    public function __construct(private readonly EzvizClient $ezviz) {}

    public function index(): JsonResponse
    {
        $devices = [];
        for ($page = 0; $page < 20; $page++) {
            $json = $this->ezviz->call('/api/lapp/device/list', ['pageStart' => $page, 'pageSize' => 50]);
            $list = $json['data'] ?? [];
            array_push($devices, ...$list);
            $total = $json['page']['total'] ?? null;
            if (count($list) < 50 || ($total !== null && count($devices) >= $total)) {
                break;
            }
        }

        return response()->json(['data' => $devices]);
    }

    public function show(string $serial): JsonResponse
    {
        $info = $this->ezviz->call('/api/lapp/device/info', ['deviceSerial' => $serial])['data'] ?? [];
        $channels = $this->ezviz->call('/api/lapp/device/camera/list', ['deviceSerial' => $serial])['data'] ?? [];

        return response()->json([
            'data' => $info,
            'channels' => $channels,
            'has_validate_code' => $this->code($serial) !== null,
        ]);
    }

    /**
     * Adds the camera to the EZVIZ account (fine if it is already there) and
     * keeps its verification code for encryption changes.
     */
    public function store(StoreCameraRequest $request): JsonResponse
    {
        $serial = $request->validated('serial');
        try {
            $this->ezviz->call('/api/lapp/device/add', [
                'deviceSerial' => $serial,
                'validateCode' => $request->validated('validate_code'),
            ]);
        } catch (EzvizException $e) {
            if ($e->ezvizCode !== '20017') { // already in this account
                throw $e;
            }
        }
        Setting::put($this->codeKey($serial), $request->validated('validate_code'));

        if ($name = $request->validated('name')) {
            $this->ezviz->call('/api/lapp/device/name/update', ['deviceSerial' => $serial, 'deviceName' => $name]);
        }

        return response()->json(['data' => ['deviceSerial' => $serial]], 201);
    }

    public function update(UpdateCameraRequest $request, string $serial): JsonResponse
    {
        $this->ezviz->call('/api/lapp/device/name/update', [
            'deviceSerial' => $serial,
            'deviceName' => $request->validated('name'),
        ]);

        return response()->json(['data' => ['deviceSerial' => $serial, 'deviceName' => $request->validated('name')]]);
    }

    public function destroy(string $serial): JsonResponse
    {
        $this->ezviz->call('/api/lapp/device/delete', ['deviceSerial' => $serial]);
        Setting::forget($this->codeKey($serial));

        return response()->json(['message' => __('messages.cameras.deleted')]);
    }

    /**
     * Short-lived (1 h) live stream URL. Cameras encode H.265, so it is
     * requested explicitly; without it EZVIZ sends an H.264 placeholder clip.
     */
    public function live(LiveStreamRequest $request, string $serial): JsonResponse
    {
        $data = $this->ezviz->call('/api/lapp/v2/live/address/get', [
            'deviceSerial' => $serial,
            'channelNo' => $request->validated('channel', 1),
            'protocol' => $request->validated('protocol', 2),
            'quality' => $request->validated('quality', 2),
            'supportH265' => 1,
            'expireTime' => 3600,
            'code' => $this->code($serial),
        ])['data'] ?? [];

        return response()->json(['url' => $data['url'] ?? null, 'expire_time' => $data['expireTime'] ?? null]);
    }

    public function capture(CaptureRequest $request, string $serial): JsonResponse
    {
        $data = $this->ezviz->call('/api/lapp/device/capture', [
            'deviceSerial' => $serial,
            'channelNo' => $request->validated('channel', 1),
        ])['data'] ?? [];

        return response()->json(['url' => $data['picUrl'] ?? null]);
    }

    public function ptz(PtzRequest $request, string $serial): JsonResponse
    {
        $start = $request->validated('action') === 'start';
        $this->ezviz->call($start ? '/api/lapp/device/ptz/start' : '/api/lapp/device/ptz/stop', [
            'deviceSerial' => $serial,
            'channelNo' => $request->validated('channel', 1),
            'direction' => $request->validated('direction'),
            'speed' => $start ? $request->validated('speed', 1) : null,
        ]);

        return response()->json(['ok' => true]);
    }

    public function encryption(EncryptionRequest $request, string $serial): JsonResponse
    {
        if ($code = $request->validated('validate_code')) {
            Setting::put($this->codeKey($serial), $code);
        }
        $enabled = $request->boolean('enabled');
        $this->ezviz->call($enabled ? '/api/lapp/device/encrypt/on' : '/api/lapp/device/encrypt/off', [
            'deviceSerial' => $serial,
            'validateCode' => $this->code($serial),
        ]);

        return response()->json(['data' => ['deviceSerial' => $serial, 'isEncrypt' => $enabled ? 1 : 0]]);
    }

    /**
     * Access token for EZVIZ's web player (EZUIKit), which streams straight
     * from EZVIZ in the browser. It is scoped to the EZVIZ account and
     * expires; the AppSecret is not exposed.
     */
    public function playerToken(): JsonResponse
    {
        return response()->json($this->ezviz->token());
    }

    private function code(string $serial): ?string
    {
        return Setting::get($this->codeKey($serial));
    }

    private function codeKey(string $serial): string
    {
        return 'ezviz.code.'.strtoupper($serial);
    }
}
