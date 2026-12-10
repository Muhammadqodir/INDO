<?php

namespace App\Http\Requests\Finance;

use App\Enums\PaymentMethod;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

/** Money received from the client, recorded on a schedule row. */
class PayRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'paid_amount' => ['required', 'integer', 'min:1', 'max:1000000000000'],
            'paid_on' => ['required', 'date'],
            'method' => ['required', Rule::enum(PaymentMethod::class)],
            'note' => ['nullable', 'string', 'max:255'],
            'receipt' => ['nullable', 'file', 'mimes:jpg,jpeg,png,heic,webp,pdf', 'max:20480'],
            'notify' => ['sometimes', 'boolean'],
        ];
    }
}
