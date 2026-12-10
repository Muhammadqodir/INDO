<?php

namespace App\Http\Requests\Projects;

use App\Http\Requests\ApiRequest;

class ReorderStagesRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'ids' => ['required', 'array', 'min:1'],
            'ids.*' => ['integer', 'distinct'],
        ];
    }
}
