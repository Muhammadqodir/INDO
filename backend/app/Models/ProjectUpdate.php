<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\Storage;

/** A news post for the client, optionally moving a stage's progress. */
class ProjectUpdate extends Model
{
    protected $fillable = ['project_id', 'stage_id', 'body', 'progress_from', 'progress_to', 'author_id'];

    protected static function booted(): void
    {
        static::deleting(fn (ProjectUpdate $update) => Storage::delete($update->photos()->pluck('path')->all()));
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    public function stage(): BelongsTo
    {
        return $this->belongsTo(Stage::class);
    }

    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'author_id');
    }

    public function photos(): HasMany
    {
        return $this->hasMany(UpdatePhoto::class);
    }
}
