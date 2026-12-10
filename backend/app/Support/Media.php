<?php

namespace App\Support;

use Illuminate\Support\Facades\URL;

/**
 * Stored files (file versions, receipts, news photos, camera snapshots) are
 * private. The API hands out short-lived signed links so images and
 * downloads work in <img>, Image.network and the browser without a token.
 */
class Media
{
    public const KINDS = ['version', 'expense', 'payment', 'photo', 'snapshot'];

    public static function url(string $kind, int $id, bool $download = false): string
    {
        $params = ['kind' => $kind, 'id' => $id];
        if ($download) {
            $params['dl'] = 1;
        }

        return URL::temporarySignedRoute('api.v1.media', now()->addHours(6), $params);
    }
}
