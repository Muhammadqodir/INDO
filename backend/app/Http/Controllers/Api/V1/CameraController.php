<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Cameras\CaptureRequest;
use App\Http\Requests\Cameras\EncryptionRequest;
use App\Http\Requests\Cameras\LiveStreamRequest;
use App\Http\Requests\Cameras\PtzRequest;
use App\Http\Requests\Cameras\StoreCameraRequest;
use App\Http\Requests\Cameras\UpdateCameraRequest;
use App\Models\Camera;
use App\Models\Project;
use App\Models\Setting;
use App\Services\Ezviz\EzvizClient;
use App\Services\Ezviz\EzvizException;
use App\Support\Media;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * EZVIZ site cameras, proxied through the EZVIZ Open Platform so the
 * AppSecret never leaves the server. Camera payloads are EZVIZ's own fields
 * (deviceSerial, deviceName, status, isEncrypt, …) plus INDO's link to a
 * project (`project_id`, `project_name`). Managers manage them; clients watch
 * the cameras of their own projects (live, capture, snapshots).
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

        $links = Camera::query()->with('project:id,name')->get()->keyBy('serial');
        foreach ($devices as &$device) {
            $serial = strtoupper((string) ($device['deviceSerial'] ?? ''));
            $camera = $links[$serial] ?? null;
            if ($camera && isset($device['status'])) {
                $this->syncStatus($camera, (int) $device['status'] === 1);
            }
            $device['project_id'] = $camera?->project_id;
            $device['project_name'] = $camera?->project?->name;
            $device['indo_name'] = $camera?->name;
        }
        unset($device);

        return response()->json(['data' => $devices]);
    }

    /**
     * Cameras of one project with their last known status (clients and managers).
     * Status is refreshed from EZVIZ when possible.
     */
    public function forProject(Project $project): JsonResponse
    {
        $cameras = $project->cameras()->get();
        if ($cameras->isNotEmpty()) {
            try {
                foreach ($cameras as $camera) {
                    $info = $this->ezviz->call('/api/lapp/device/info', ['deviceSerial' => $camera->serial])['data'] ?? [];
                    if (isset($info['status'])) {
                        $this->syncStatus($camera, (int) $info['status'] === 1);
                    }
                }
            } catch (EzvizException) {
                // Keep the last known status.
            }
        }

        return response()->json(['data' => $cameras->map(fn (Camera $c) => $this->cameraJson($c))->values()]);
    }

    /** Daily pictures of the last 30 days. */
    public function snapshots(string $serial): JsonResponse
    {
        $camera = Camera::query()->where('serial', strtoupper($serial))->firstOrFail();

        return response()->json(['data' => $camera->snapshots()->limit(31)->get()->map(fn ($s) => [
            'id' => $s->id,
            'url' => Media::url('snapshot', $s->id),
            'taken_at' => $s->taken_at->toIso8601String(),
        ])]);
    }

    public function show(string $serial): JsonResponse
    {
        $info = $this->ezviz->call('/api/lapp/device/info', ['deviceSerial' => $serial])['data'] ?? [];
        $channels = $this->ezviz->call('/api/lapp/device/camera/list', ['deviceSerial' => $serial])['data'] ?? [];

        return response()->json([
            'data' => $info,
            'channels' => $channels,
            'has_validate_code' => $this->code($serial) !== null,
            'link' => ($camera = Camera::query()->where('serial', strtoupper($serial))->first()) ? $this->cameraJson($camera) : null,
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
        $camera = Camera::query()->updateOrCreate(['serial' => $serial], array_filter([
            'name' => $request->validated('name'),
            'project_id' => $request->validated('project_id'),
        ], fn ($v) => $v !== null));

        return response()->json(['data' => ['deviceSerial' => $serial, ...$this->cameraJson($camera)]], 201);
    }

    /** Renames the camera (in EZVIZ too) and/or links it to a project (null unlinks). */
    public function update(UpdateCameraRequest $request, string $serial): JsonResponse
    {
        $serial = strtoupper($serial);
        $camera = Camera::query()->firstOrNew(['serial' => $serial]);
        if ($request->filled('name')) {
            $this->ezviz->call('/api/lapp/device/name/update', [
                'deviceSerial' => $serial,
                'deviceName' => $request->validated('name'),
            ]);
            $camera->name = $request->validated('name');
        }
        if ($request->has('project_id')) {
            $camera->project_id = $request->validated('project_id');
        }
        if ($request->has('position')) {
            $camera->position = (int) $request->validated('position');
        }
        $camera->save();

        return response()->json(['data' => [
            'deviceSerial' => $serial,
            'deviceName' => $camera->name,
            ...$this->cameraJson($camera),
        ]]);
    }

    public function destroy(string $serial): JsonResponse
    {
        $this->ezviz->call('/api/lapp/device/delete', ['deviceSerial' => $serial]);
        Setting::forget($this->codeKey($serial));
        Camera::query()->where('serial', strtoupper($serial))->get()->each->delete();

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
     * from EZVIZ in the browser. It is scoped to the whole EZVIZ account
     * and expires; the AppSecret is not exposed. Managers always get it;
     * clients only when INDO_SHARE_PLAYER_TOKEN is on (see config/indo.php).
     */
    public function playerToken(Request $request): JsonResponse
    {
        abort_unless($request->user()->isManager() || config('indo.ezviz.share_player_token'), 403, __('messages.cameras.web_live_unavailable'));

        return response()->json($this->ezviz->token());
    }

    /** @return array<string, mixed> */
    private function cameraJson(Camera $camera): array
    {
        $snapshot = $camera->snapshots()->first();

        return [
            'serial' => $camera->serial,
            'name' => $camera->name ?? $camera->serial,
            'channel' => $camera->channel,
            'project_id' => $camera->project_id,
            'is_online' => $camera->is_online,
            'status_changed_at' => $camera->status_changed_at?->toIso8601String(),
            'latest_snapshot_url' => $snapshot ? Media::url('snapshot', $snapshot->id) : null,
            'latest_snapshot_at' => $snapshot?->taken_at->toIso8601String(),
        ];
    }

    private function syncStatus(Camera $camera, bool $online): void
    {
        if ($camera->is_online !== $online) {
            $camera->forceFill(['is_online' => $online, 'status_changed_at' => now()])->save();
        }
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
