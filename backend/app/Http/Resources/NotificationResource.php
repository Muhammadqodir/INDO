<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Notifications\DatabaseNotification;

/**
 * Renders a stored ProjectEvent in the reader's language.
 *
 * @mixin DatabaseNotification
 */
class NotificationResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        $data = $this->data;
        $kind = $data['kind'] ?? 'unknown';
        $params = collect($data['params'] ?? [])
            ->map(fn ($v, $k) => in_array($k, ['amount'], true) && is_numeric($v) ? self::money((int) $v) : $v)
            ->all();
        $params['project'] = $data['project_name'] ?? '';

        return [
            'id' => $this->id,
            'kind' => $kind,
            'project_id' => $data['project_id'] ?? null,
            'title' => __("notifications.$kind.title", $params),
            'body' => __("notifications.$kind.body", $params),
            'link' => $data['link'] ?? null,
            'read_at' => $this->read_at?->toIso8601String(),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }

    /** 250000000 → "250 000 000 so‘m" (the unit follows the locale). */
    public static function money(int $amount): string
    {
        return number_format($amount, 0, '', ' ').' '.__('notifications.currency');
    }
}
