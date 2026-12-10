<?php

namespace App\Http\Requests\Projects;

use App\Enums\ProjectStatus;
use App\Enums\ProjectType;
use App\Enums\UserRole;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

class SaveProjectRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'name' => [$this->req(), 'string', 'max:255'],
            'type' => [$this->req(), Rule::enum(ProjectType::class)],
            'status' => ['sometimes', Rule::enum(ProjectStatus::class)],
            'address' => ['nullable', 'string', 'max:255'],
            'area' => ['nullable', 'numeric', 'min:0', 'max:1000000'],
            'currency' => ['sometimes', 'string', Rule::in(['UZS'])],
            'description' => ['nullable', 'string', 'max:5000'],
            'starts_on' => ['nullable', 'date'],
            'handover_on' => ['nullable', 'date', 'after_or_equal:starts_on'],
            'manager_id' => ['nullable', Rule::exists('users', 'id')->where('role', UserRole::Manager->value)],
            'client_ids' => ['sometimes', 'array'],
            'client_ids.*' => ['integer', Rule::exists('users', 'id')->where('role', UserRole::Client->value)],
            'default_stages' => ['sometimes', 'boolean'],
        ];
    }
}
