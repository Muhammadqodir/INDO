<?php

namespace App\Http\Requests\Files;

use App\Enums\FileCategory;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

class UpdateFileRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'title' => ['sometimes', 'string', 'max:255'],
            'category' => ['sometimes', Rule::enum(FileCategory::class)],
            'is_hidden' => ['sometimes', 'boolean'],
        ];
    }
}
