<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** An EZVIZ camera, optionally linked to a project. */
class Camera extends Model
{
    /** Column defaults, so new models have them before a refresh. */
    protected $attributes = ['channel' => 1, 'position' => 0];

    protected $fillable = ['serial', 'project_id', 'name', 'channel', 'position', 'is_online', 'status_changed_at'];

    protected function casts(): array
    {
        return ['is_online' => 'boolean', 'status_changed_at' => 'datetime', 'channel' => 'integer'];
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    public function snapshots(): HasMany
    {
        return $this->hasMany(CameraSnapshot::class)->latest('taken_at');
    }
}
