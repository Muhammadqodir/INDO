<?php

namespace App\Http\Requests\Cameras;

use Illuminate\Foundation\Http\FormRequest;

class CaptureRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('watch-camera', (string) $this->route('serial'));
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'channel' => ['sometimes', 'integer', 'between:1,64'],
        ];
    }
}
