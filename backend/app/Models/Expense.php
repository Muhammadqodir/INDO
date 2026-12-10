<?php

namespace App\Models;

use App\Enums\CostType;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Expense extends Model
{
    /** Column defaults, so new models have them before a refresh. */
    protected $attributes = ['visible_to_client' => true];

    protected $fillable = ['project_id', 'stage_id', 'estimate_line_id', 'title', 'type', 'quantity', 'unit', 'unit_price', 'amount', 'spent_on', 'supplier', 'receipt_path', 'visible_to_client', 'created_by'];

    protected function casts(): array
    {
        return [
            'type' => CostType::class,
            'quantity' => 'float',
            'unit_price' => 'integer',
            'amount' => 'integer',
            'spent_on' => 'date',
            'visible_to_client' => 'boolean',
        ];
    }

    /** Clients only see expenses the manager chose to show. @param Builder<Expense> $query */
    public function scopeVisibleTo(Builder $query, User $user): void
    {
        if (! $user->isManager()) {
            $query->where('visible_to_client', true);
        }
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    public function stage(): BelongsTo
    {
        return $this->belongsTo(Stage::class);
    }

    public function line(): BelongsTo
    {
        return $this->belongsTo(EstimateLine::class, 'estimate_line_id')->withTrashed();
    }

    public function author(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }
}
