<?php

namespace App\Http\Requests\Files;

use App\Http\Requests\ApiRequest;

class StoreVersionRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'file' => ['required', 'file', 'max:204800'],
            'note' => ['nullable', 'string', 'max:1000'],
            'notify' => ['sometimes', 'boolean'],
        ];
    }
}
