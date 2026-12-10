<?php

namespace App\Http\Resources;

use App\Models\ProjectFile;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin ProjectFile
 */
class ProjectFileResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'project_id' => $this->project_id,
            'category' => $this->category->value,
            'title' => $this->title,
            'is_hidden' => $this->is_hidden,
            'current' => $this->latestVersion ? new FileVersionResource($this->latestVersion) : null,
            'versions_count' => $this->versions_count ?? $this->versions()->count(),
            'versions' => FileVersionResource::collection($this->whenLoaded('versions')),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
