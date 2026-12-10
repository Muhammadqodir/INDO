<?php

namespace App\Http\Requests\Files;

use App\Enums\FileCategory;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

class StoreFileRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'title' => ['required', 'string', 'max:255'],
            'category' => ['required', Rule::enum(FileCategory::class)],
            'file' => ['required', 'file', 'max:204800'],
            'note' => ['nullable', 'string', 'max:1000'],
            'is_hidden' => ['sometimes', 'boolean'],
            'notify' => ['sometimes', 'boolean'],
        ];
    }
}
