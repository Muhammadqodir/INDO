<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Facades\Storage;

class CameraSnapshot extends Model
{
    protected $fillable = ['camera_id', 'path', 'taken_at'];

    protected function casts(): array
    {
        return ['taken_at' => 'datetime'];
    }

    protected static function booted(): void
    {
        static::deleting(fn (CameraSnapshot $s) => Storage::delete($s->path));
    }

    public function camera(): BelongsTo
    {
        return $this->belongsTo(Camera::class);
    }
}
