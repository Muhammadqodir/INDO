<?php

namespace App\Http\Requests\Finance;

use App\Enums\CostType;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

/**
 * The whole smeta: every stage with its lines. Saving it makes a new version.
 * Lines with an `id` are kept (and updated); lines left out are removed.
 */
class SaveEstimateRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        $project = $this->route('project');

        return [
            'note' => ['nullable', 'string', 'max:255'],
            'stages' => ['required', 'array'],
            'stages.*.id' => ['required', 'integer', 'distinct', Rule::exists('stages', 'id')->where('project_id', $project->id)],
            'stages.*.lines' => ['present', 'array'],
            'stages.*.lines.*.id' => ['nullable', 'integer', Rule::exists('estimate_lines', 'id')->where('project_id', $project->id)],
            'stages.*.lines.*.name' => ['required', 'string', 'max:255'],
            'stages.*.lines.*.type' => ['required', Rule::enum(CostType::class)],
            'stages.*.lines.*.unit' => ['nullable', 'string', 'max:16'],
            'stages.*.lines.*.quantity' => ['required', 'numeric', 'min:0', 'max:100000000'],
            'stages.*.lines.*.unit_price' => ['required', 'integer', 'min:0', 'max:1000000000000'],
        ];
    }
}
