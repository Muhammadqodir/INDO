<?php

namespace App\Services;

use App\Models\Project;
use App\Notifications\ProjectEvent;
use Illuminate\Support\Facades\Notification;

class Notifier
{
    /**
     * Tells the project's active clients.
     *
     * @param  array<string, scalar|null>  $params
     * @param  array{screen: string, id?: int}|null  $link
     */
    public static function clients(Project $project, string $kind, array $params = [], ?array $link = null): void
    {
        $clients = $project->clients()->where('is_active', true)->get();
        if ($clients->isNotEmpty()) {
            Notification::send($clients, new ProjectEvent($kind, $project, $params, $link));
        }
    }
}
