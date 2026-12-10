<?php

namespace App\Console\Commands;

use App\Models\Camera;
use App\Models\CameraSnapshot;
use App\Services\Ezviz\EzvizClient;
use App\Services\Ezviz\EzvizException;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Throwable;

/**
 * Daily picture from every camera linked to a project (scheduled at 12:00),
 * kept for 30 days.
 */
class TakeCameraSnapshots extends Command
{
    protected $signature = 'indo:camera-snapshots';

    protected $description = 'Take the daily picture from each project camera';

    public const KEEP_DAYS = 30;

    public function handle(EzvizClient $ezviz): int
    {
        CameraSnapshot::query()->where('taken_at', '<', now()->subDays(self::KEEP_DAYS))->get()->each->delete();

        if (! $ezviz->configured()) {
            return self::SUCCESS;
        }

        foreach (Camera::query()->whereNotNull('project_id')->get() as $camera) {
            try {
                $url = $ezviz->call('/api/lapp/device/capture', [
                    'deviceSerial' => $camera->serial,
                    'channelNo' => $camera->channel,
                ])['data']['picUrl'] ?? null;
                if (! $url) {
                    continue;
                }
                $image = Http::timeout(30)->get($url)->throw()->body();
                $path = 'projects/'.$camera->project_id.'/snapshots/'.$camera->serial.'-'.now()->format('Ymd-His').'.jpg';
                Storage::put($path, $image);
                $camera->snapshots()->create(['path' => $path, 'taken_at' => now()]);
            } catch (EzvizException|Throwable $e) {
                $this->warn($camera->serial.': '.$e->getMessage());
            }
        }

        return self::SUCCESS;
    }
}
