<?php

namespace App\Http\Requests\Files;

use Illuminate\Foundation\Http\FormRequest;

class StoreFileVersionRequest extends FormRequest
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
        return $this->uploadRules();
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return __('fields');
    }
}
