<?php

namespace App\Models;

use App\Enums\FileCategory;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

#[Fillable(['project_id', 'category', 'name', 'created_by'])]
class ProjectFile extends Model
{
    protected static function booted(): void
    {
        static::deleted(function (ProjectFile $file) {
            Storage::disk('local')->deleteDirectory($file->storageDirectory());
        });
    }

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return ['category' => FileCategory::class];
    }

    /** @return BelongsTo<Project, $this> */
    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    /** @return HasMany<ProjectFileVersion, $this> */
    public function versions(): HasMany
    {
        return $this->hasMany(ProjectFileVersion::class)->orderByDesc('version');
    }

    /** @return HasOne<ProjectFileVersion, $this> */
    public function latestVersion(): HasOne
    {
        return $this->hasOne(ProjectFileVersion::class)->ofMany('version', 'max');
    }

    public function storageDirectory(): string
    {
        return 'projects/'.$this->project_id.'/'.$this->getKey();
    }

    /**
     * Stores an upload as the next version of this file.
     */
    public function addVersion(UploadedFile $upload, User $uploader, ?string $note = null): ProjectFileVersion
    {
        return DB::transaction(function () use ($upload, $uploader, $note) {
            $number = (int) $this->versions()->lockForUpdate()->max('version') + 1;
            $extension = strtolower($upload->getClientOriginalExtension() ?: $upload->extension() ?: 'bin');
            $path = $upload->storeAs(
                $this->storageDirectory(),
                'v'.$number.'-'.Str::random(12).'.'.$extension,
                'local',
            );

            $version = $this->versions()->create([
                'version' => $number,
                'path' => $path,
                'original_name' => Str::limit($upload->getClientOriginalName(), 250, ''),
                'mime' => $upload->getMimeType(),
                'size' => $upload->getSize(),
                'note' => $note,
                'uploaded_by' => $uploader->getKey(),
            ]);

            $this->touch();

            return $version;
        });
    }
}
