<?php

namespace App\Notifications;

use App\Models\Project;
use Illuminate\Notifications\Notification;

/**
 * In-app notification about something that happened in a project. Only the
 * kind and its parameters are stored; the text is rendered in the reader's
 * language when listed (see NotificationResource and lang/x/notifications.php).
 *
 * Kinds: payment_due, payment_received, expense_added, stage_progress,
 * update_posted, file_version, camera_offline.
 */
class ProjectEvent extends Notification
{
    /**
     * @param  array<string, scalar|null>  $params  values for the text, e.g. amount, stage, title
     * @param  array{screen: string, id?: int}|null  $link  where the app opens it
     */
    public function __construct(
        public string $kind,
        public Project $project,
        public array $params = [],
        public ?array $link = null,
    ) {}

    /** @return list<string> */
    public function via(object $notifiable): array
    {
        return ['database'];
    }

    /** @return array<string, mixed> */
    public function toDatabase(object $notifiable): array
    {
        return [
            'kind' => $this->kind,
            'project_id' => $this->project->id,
            'project_name' => $this->project->name,
            'params' => $this->params,
            'link' => $this->link,
        ];
    }
}
