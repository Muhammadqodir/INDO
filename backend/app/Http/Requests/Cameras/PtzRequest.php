<?php

namespace App\Http\Requests\Cameras;

use Illuminate\Foundation\Http\FormRequest;

class PtzRequest extends FormRequest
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
            'action' => ['required', 'in:start,stop'],
            'channel' => ['sometimes', 'integer', 'between:1,64'],
            // 0 up, 1 down, 2 left, 3 right, 4–7 diagonals, 8/9 zoom in/out.
            'direction' => ['required_if:action,start', 'nullable', 'integer', 'between:0,16'],
            // 0 slow, 1 normal, 2 fast.
            'speed' => ['sometimes', 'integer', 'between:0,2'],
        ];
    }
}
