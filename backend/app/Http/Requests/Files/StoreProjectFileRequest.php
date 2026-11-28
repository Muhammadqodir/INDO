<?php

namespace App\Http\Requests\Files;

use App\Enums\FileCategory;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreProjectFileRequest extends FormRequest
{
    use UploadRules;

    public function authorize(): bool
    {
        return $this->user()->can('manageFiles', $this->route('project'));
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            ...$this->uploadRules(),
            'category' => ['required', Rule::enum(FileCategory::class)],
            'name' => ['nullable', 'string', 'max:255'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return __('fields');
    }
}
