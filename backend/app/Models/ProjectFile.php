<?php

namespace App\Models;

use App\Enums\FileCategory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;
use Illuminate\Support\Facades\Storage;

class ProjectFile extends Model
{
    /** Column defaults, so new models have them before a refresh. */
    protected $attributes = ['is_hidden' => false];

    protected $fillable = ['project_id', 'category', 'title', 'is_hidden', 'created_by'];

    protected function casts(): array
    {
        return ['category' => FileCategory::class, 'is_hidden' => 'boolean'];
    }

    protected static function booted(): void
    {
        static::deleting(function (ProjectFile $file) {
            Storage::delete($file->versions()->pluck('path')->all());
        });
    }

    /** @param Builder<ProjectFile> $query */
    public function scopeVisibleTo(Builder $query, User $user): void
    {
        if (! $user->isManager()) {
            $query->where('is_hidden', false);
        }
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    public function versions(): HasMany
    {
        return $this->hasMany(FileVersion::class)->orderByDesc('number');
    }

    public function latestVersion(): HasOne
    {
        return $this->hasOne(FileVersion::class)->latestOfMany('number');
    }
}
