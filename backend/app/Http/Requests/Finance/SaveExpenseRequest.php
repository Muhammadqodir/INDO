<?php

namespace App\Http\Requests\Finance;

use App\Enums\CostType;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

/**
 * Amount is taken as given, or computed as quantity × unit price.
 * Multipart (receipt photo); updates may be sent as POST with _method=PUT.
 */
class SaveExpenseRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        $projectId = $this->route('project')?->id ?? $this->route('expense')->project_id;

        return [
            'title' => [$this->req(), 'string', 'max:255'],
            'type' => [$this->req(), Rule::enum(CostType::class)],
            'estimate_line_id' => ['nullable', 'integer', Rule::exists('estimate_lines', 'id')->where('project_id', $projectId)],
            'stage_id' => ['nullable', 'integer', Rule::exists('stages', 'id')->where('project_id', $projectId)],
            'quantity' => ['nullable', 'numeric', 'min:0', 'max:100000000'],
            'unit' => ['nullable', 'string', 'max:16'],
            'unit_price' => ['nullable', 'integer', 'min:0', 'max:1000000000000'],
            'amount' => ['nullable', 'required_without_all:quantity,unit_price', 'integer', 'min:0', 'max:1000000000000'],
            'spent_on' => [$this->req(), 'date'],
            'supplier' => ['nullable', 'string', 'max:255'],
            'receipt' => ['nullable', 'file', 'mimes:jpg,jpeg,png,heic,webp,pdf', 'max:20480'],
            'remove_receipt' => ['sometimes', 'boolean'],
            'visible_to_client' => ['sometimes', 'boolean'],
        ];
    }
}
