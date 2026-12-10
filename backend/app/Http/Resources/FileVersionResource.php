<?php

namespace App\Http\Resources;

use App\Models\FileVersion;
use App\Support\Media;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin FileVersion
 */
class FileVersionResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'number' => $this->number,
            'original_name' => $this->original_name,
            'mime' => $this->mime,
            'size' => $this->size,
            'note' => $this->note,
            'is_image' => str_starts_with((string) $this->mime, 'image/'),
            'url' => Media::url('version', $this->id),
            'download_url' => Media::url('version', $this->id, download: true),
            'uploaded_by' => $this->uploader?->name,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
