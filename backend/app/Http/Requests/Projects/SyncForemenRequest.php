<?php

namespace App\Http\Requests\Projects;

use Illuminate\Foundation\Http\FormRequest;

class SyncForemenRequest extends FormRequest
{
    use ForemanRules;

    public function authorize(): bool
    {
        return $this->user()->can('assignForemen', $this->route('project'));
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return $this->foremanRules('present');
    }

    /**
     * @return array<string, string>
     */
    public function attributes(): array
    {
        return __('fields');
    }
}
