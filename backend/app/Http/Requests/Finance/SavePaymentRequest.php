<?php

namespace App\Http\Requests\Finance;

use App\Http\Requests\ApiRequest;

/** A row of the payment schedule (planned money from the client). */
class SavePaymentRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'title' => [$this->req(), 'string', 'max:255'],
            'due_on' => ['nullable', 'date'],
            'amount' => [$this->req(), 'integer', 'min:1', 'max:1000000000000'],
            'note' => ['nullable', 'string', 'max:255'],
        ];
    }
}
