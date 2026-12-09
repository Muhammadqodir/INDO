<?php

namespace App\Http\Requests\Cameras;

use App\Services\Ezviz\EzvizClient;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateEzvizSettingsRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('cameras');
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'app_key' => ['required', 'string', 'max:128', 'regex:/^[A-Za-z0-9]+$/'],
            'app_secret' => ['required', 'string', 'max:256', 'regex:/^[A-Za-z0-9]+$/'],
            // Omitted or null: detect it.
            'region' => ['nullable', Rule::in(array_keys(EzvizClient::REGIONS))],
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
