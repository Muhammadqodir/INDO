<?php

namespace App\Http\Resources;

use App\Models\Expense;
use App\Support\Media;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Expense
 */
class ExpenseResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'project_id' => $this->project_id,
            'stage_id' => $this->stage_id,
            'stage_name' => $this->stage?->name,
            'estimate_line_id' => $this->estimate_line_id,
            'line_name' => $this->line?->name,
            'title' => $this->title,
            'type' => $this->type->value,
            'quantity' => $this->quantity,
            'unit' => $this->unit,
            'unit_price' => $this->unit_price,
            'amount' => $this->amount,
            'spent_on' => $this->spent_on->toDateString(),
            'supplier' => $this->supplier,
            'receipt_url' => $this->receipt_path ? Media::url('expense', $this->id) : null,
            'visible_to_client' => $this->visible_to_client,
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
