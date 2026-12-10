<?php

namespace App\Models;

use App\Enums\CostType;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

class EstimateLine extends Model
{
    use SoftDeletes;

    protected $fillable = ['project_id', 'stage_id', 'position', 'name', 'type', 'unit', 'quantity', 'unit_price', 'amount'];

    protected function casts(): array
    {
        return ['type' => CostType::class, 'quantity' => 'float', 'unit_price' => 'integer', 'amount' => 'integer'];
    }

    public function stage(): BelongsTo
    {
        return $this->belongsTo(Stage::class);
    }

    public function expenses(): HasMany
    {
        return $this->hasMany(Expense::class);
    }
}
