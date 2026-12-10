<?php

namespace App\Http\Resources;

use App\Models\Project;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Project with its list stats (progress, current stage, payment share).
 * Stages and clients must be loaded; `finance` is added by the controller.
 *
 * @mixin Project
 */
class ProjectResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        $stage = $this->currentStage();
        $stages = $this->stages;

        return [
            'id' => $this->id,
            'name' => $this->name,
            'type' => $this->type->value,
            'status' => $this->status->value,
            'address' => $this->address,
            'area' => $this->area,
            'currency' => $this->currency,
            'description' => $this->description,
            'starts_on' => $this->starts_on?->toDateString(),
            'handover_on' => $this->handover_on?->toDateString(),
            'manager' => $this->manager ? new PersonResource($this->manager) : null,
            'clients' => PersonResource::collection($this->clients),
            'progress' => $this->progress(),
            'stages_count' => $stages->count(),
            'stages_done' => $stages->where('progress', 100)->count(),
            'current_stage' => $stage ? [
                'id' => $stage->id,
                'name' => $stage->name,
                'progress' => $stage->progress,
                'number' => $stages->search(fn ($s) => $s->id === $stage->id) + 1,
            ] : null,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
