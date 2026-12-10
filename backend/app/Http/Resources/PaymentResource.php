<?php

namespace App\Http\Resources;

use App\Models\Payment;
use App\Support\Media;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Payment
 */
class PaymentResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'project_id' => $this->project_id,
            'title' => $this->title,
            'due_on' => $this->due_on?->toDateString(),
            'amount' => $this->amount,
            'status' => $this->status->value,
            'paid_on' => $this->paid_on?->toDateString(),
            'paid_amount' => $this->paid_amount,
            'method' => $this->method?->value,
            'note' => $this->note,
            'receipt_url' => $this->receipt_path ? Media::url('payment', $this->id) : null,
            'reminded_at' => $this->when($request->user()?->isManager(), fn () => $this->reminded_at?->toIso8601String()),
        ];
    }
}
