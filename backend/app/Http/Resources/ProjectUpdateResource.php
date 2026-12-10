<?php

namespace App\Http\Resources;

use App\Models\ProjectUpdate;
use App\Support\Media;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin ProjectUpdate
 */
class ProjectUpdateResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'project_id' => $this->project_id,
            'stage_id' => $this->stage_id,
            'stage_name' => $this->stage?->name,
            'body' => $this->body,
            'progress_from' => $this->progress_from,
            'progress_to' => $this->progress_to,
            'author' => $this->author ? new PersonResource($this->author) : null,
            'photos' => $this->photos->map(fn ($p) => ['id' => $p->id, 'url' => Media::url('photo', $p->id)])->values(),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
