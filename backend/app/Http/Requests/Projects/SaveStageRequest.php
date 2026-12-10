<?php

namespace App\Http\Requests\Projects;

use App\Http\Requests\ApiRequest;

class SaveStageRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'name' => [$this->req(), 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:2000'],
            'starts_on' => ['nullable', 'date'],
            'ends_on' => ['nullable', 'date', 'after_or_equal:starts_on'],
            'progress' => ['sometimes', 'integer', 'between:0,100'],
        ];
    }
}
