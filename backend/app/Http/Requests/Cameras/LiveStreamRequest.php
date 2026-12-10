<?php

namespace App\Http\Requests\Cameras;

use Illuminate\Foundation\Http\FormRequest;

class LiveStreamRequest extends FormRequest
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
            // 1 HD, 2 smooth (sub-stream).
            'quality' => ['sometimes', 'integer', 'in:1,2'],
            // 1 ezopen, 2 HLS, 3 RTMP, 4 FLV.
            'protocol' => ['sometimes', 'integer', 'between:1,4'],
        ];
    }
}
