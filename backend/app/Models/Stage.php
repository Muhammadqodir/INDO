<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Stage extends Model
{
    /** Column defaults, so new models have them before a refresh. */
    protected $attributes = ['progress' => 0, 'position' => 0];

    protected $fillable = ['project_id', 'position', 'name', 'description', 'starts_on', 'ends_on', 'progress'];

    protected function casts(): array
    {
        return ['starts_on' => 'date', 'ends_on' => 'date', 'progress' => 'integer', 'position' => 'integer'];
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    public function lines(): HasMany
    {
        return $this->hasMany(EstimateLine::class)->orderBy('position')->orderBy('id');
    }

    public function expenses(): HasMany
    {
        return $this->hasMany(Expense::class);
    }
}
