<?php

namespace App\Http\Requests\Cameras;

use Illuminate\Foundation\Http\FormRequest;

class EncryptionRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('cameras');
    }

    protected function prepareForValidation(): void
    {
        if ($this->filled('validate_code')) {
            $this->merge(['validate_code' => strtoupper(trim((string) $this->input('validate_code')))]);
        }
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'enabled' => ['required', 'boolean'],
            'validate_code' => ['nullable', 'string', 'size:6', 'regex:/^[A-Z]+$/'],
        ];
    }
}
