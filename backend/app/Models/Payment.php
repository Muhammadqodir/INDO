<?php

namespace App\Models;

use App\Enums\PaymentMethod;
use App\Enums\PaymentStatus;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Payment extends Model
{
    /** Column defaults, so new models have them before a refresh. */
    protected $attributes = ['status' => 'planned'];

    protected $fillable = ['project_id', 'title', 'due_on', 'amount', 'status', 'paid_on', 'paid_amount', 'method', 'note', 'receipt_path', 'reminded_at'];

    protected function casts(): array
    {
        return [
            'status' => PaymentStatus::class,
            'method' => PaymentMethod::class,
            'due_on' => 'date',
            'paid_on' => 'date',
            'amount' => 'integer',
            'paid_amount' => 'integer',
            'reminded_at' => 'datetime',
        ];
    }

    public function project(): BelongsTo
    {
        return $this->belongsTo(Project::class);
    }

    public function isPaid(): bool
    {
        return $this->status === PaymentStatus::Paid;
    }
}
