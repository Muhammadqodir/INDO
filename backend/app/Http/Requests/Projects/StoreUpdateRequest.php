<?php

namespace App\Http\Requests\Projects;

use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

/** News post; may also move a stage's progress. Needs text, photos or a progress change. */
class StoreUpdateRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return [
            'stage_id' => ['nullable', 'required_with:progress', Rule::exists('stages', 'id')->where('project_id', $this->route('project')->id)],
            'progress' => ['nullable', 'integer', 'between:0,100'],
            'body' => ['nullable', 'required_without_all:progress,photos', 'string', 'max:5000'],
            'photos' => ['sometimes', 'array', 'max:10'],
            'photos.*' => ['image', 'max:20480'],
            'notify' => ['sometimes', 'boolean'],
        ];
    }
}
