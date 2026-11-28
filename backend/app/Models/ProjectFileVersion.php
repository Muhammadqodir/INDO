<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\URL;

#[Fillable(['version', 'path', 'original_name', 'mime', 'size', 'note', 'uploaded_by'])]
class ProjectFileVersion extends Model
{
    public const IMAGE_MIMES = ['image/jpeg', 'image/png', 'image/webp', 'image/gif'];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return ['version' => 'integer', 'size' => 'integer'];
    }

    /** @return BelongsTo<ProjectFile, $this> */
    public function file(): BelongsTo
    {
        return $this->belongsTo(ProjectFile::class, 'project_file_id');
    }

    /** @return BelongsTo<User, $this> */
    public function uploader(): BelongsTo
    {
        return $this->belongsTo(User::class, 'uploaded_by');
    }

    public function isImage(): bool
    {
        return in_array($this->mime, self::IMAGE_MIMES, true);
    }

    /** Images and PDFs may open in the browser; everything else downloads. */
    public function canDisplayInline(): bool
    {
        return $this->isImage() || $this->mime === 'application/pdf';
    }

    /**
     * Short-lived link that works without the bearer token (browser tabs,
     * image widgets). Expiry is rounded to the hour so the URL stays stable
     * for image caches within that hour.
     */
    public function signedUrl(bool $download = false): string
    {
        $expires = Carbon::now()->addHours(2)->startOfHour();

        return URL::temporarySignedRoute('api.v1.downloads.show', $expires, array_filter([
            'version' => $this->getKey(),
            'download' => $download ? 1 : null,
        ]));
    }
}
