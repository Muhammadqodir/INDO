<?php

namespace App\Console\Commands;

use App\Models\Camera;
use App\Services\Ezviz\EzvizClient;
use App\Services\Ezviz\EzvizException;
use App\Services\Notifier;
use Illuminate\Console\Command;

/**
 * Refreshes the online status of linked cameras from EZVIZ and tells the
 * project's clients when one goes offline.
 */
class CheckCameraStatus extends Command
{
    protected $signature = 'indo:camera-status';

    protected $description = 'Refresh camera online status from EZVIZ';

    public function handle(EzvizClient $ezviz): int
    {
        if (! $ezviz->configured() || ! Camera::query()->exists()) {
            return self::SUCCESS;
        }

        try {
            $status = [];
            for ($page = 0; $page < 20; $page++) {
                $list = $ezviz->call('/api/lapp/device/list', ['pageStart' => $page, 'pageSize' => 50])['data'] ?? [];
                foreach ($list as $device) {
                    $status[strtoupper((string) $device['deviceSerial'])] = (int) ($device['status'] ?? 0) === 1;
                }
                if (count($list) < 50) {
                    break;
                }
            }
        } catch (EzvizException $e) {
            $this->warn($e->getMessage());

            return self::FAILURE;
        }

        foreach (Camera::query()->with('project')->get() as $camera) {
            $online = $status[$camera->serial] ?? false;
            if ($camera->is_online === $online) {
                continue;
            }
            $wasOnline = $camera->is_online;
            $camera->forceFill(['is_online' => $online, 'status_changed_at' => now()])->save();
            if ($wasOnline === true && ! $online && $camera->project) {
                Notifier::clients($camera->project, 'camera_offline', ['camera' => $camera->name ?? $camera->serial], ['screen' => 'cameras']);
            }
        }

        return self::SUCCESS;
    }
}
