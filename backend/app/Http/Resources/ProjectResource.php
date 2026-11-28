<?php

namespace App\Http\Resources;

use App\Models\Project;
use App\Models\ProjectFileVersion;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Project
 */
class ProjectResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'address' => $this->address,
            'description' => $this->description,
            'status' => $this->status->value,
            'foremen' => ForemanResource::collection($this->whenLoaded('foremen')),
            'files_count' => $this->whenCounted('files'),
            'cover_url' => $this->when(
                $this->resource->relationLoaded('cover'),
                fn () => $this->coverUrl(),
            ),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }

    private function coverUrl(): ?string
    {
        $cover = $this->resource->getRelation('cover');

        return $cover instanceof ProjectFileVersion ? $cover->signedUrl() : null;
    }
}
