<?php

namespace App\Http\Requests\Files;

trait UploadRules
{
    /**
     * @return array<string, mixed>
     */
    protected function uploadRules(): array
    {
        return [
            'file' => [
                'required',
                'file',
                'max:'.config('indo.uploads.max_kb'),
                'extensions:'.implode(',', config('indo.uploads.extensions')),
            ],
            'note' => ['nullable', 'string', 'max:500'],
        ];
    }
}
