<?php

namespace App\Http\Resources;

use App\Models\ProjectFileVersion;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin ProjectFileVersion
 */
class ProjectFileVersionResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'version' => $this->version,
            'original_name' => $this->original_name,
            'extension' => strtolower(pathinfo($this->original_name, PATHINFO_EXTENSION)),
            'mime' => $this->mime,
            'size' => $this->size,
            'note' => $this->note,
            'is_image' => $this->isImage(),
            'uploaded_by' => $this->whenLoaded('uploader', fn () => $this->uploader
                ? ['id' => $this->uploader->id, 'name' => $this->uploader->name]
                : null),
            'url' => $this->signedUrl(),
            'download_url' => $this->signedUrl(download: true),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
