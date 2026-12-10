<?php

namespace App\Http\Requests\Cameras;

use Illuminate\Foundation\Http\FormRequest;

class StoreCameraRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('cameras');
    }

    protected function prepareForValidation(): void
    {
        $this->merge([
            'serial' => strtoupper(trim((string) $this->input('serial'))),
            'validate_code' => strtoupper(trim((string) $this->input('validate_code'))),
        ]);
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'serial' => ['required', 'string', 'max:32', 'regex:/^[A-Z0-9]+$/'],
            // The 6 capital letters on the camera label.
            'validate_code' => ['required', 'string', 'size:6', 'regex:/^[A-Z]+$/'],
            'name' => ['nullable', 'string', 'max:50'],
            'project_id' => ['nullable', 'integer', 'exists:projects,id'],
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
