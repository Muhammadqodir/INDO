<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class FileVersion extends Model
{
    protected $fillable = ['project_file_id', 'number', 'path', 'original_name', 'mime', 'size', 'note', 'uploaded_by'];

    protected function casts(): array
    {
        return ['number' => 'integer', 'size' => 'integer'];
    }

    public function file(): BelongsTo
    {
        return $this->belongsTo(ProjectFile::class, 'project_file_id');
    }

    public function uploader(): BelongsTo
    {
        return $this->belongsTo(User::class, 'uploaded_by');
    }
}
