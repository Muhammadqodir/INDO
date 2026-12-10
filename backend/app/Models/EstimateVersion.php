<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class EstimateVersion extends Model
{
    protected $fillable = ['project_id', 'number', 'total', 'note', 'snapshot', 'created_by'];

    protected function casts(): array
    {
        return ['snapshot' => 'array', 'total' => 'integer', 'number' => 'integer'];
    }

    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}
