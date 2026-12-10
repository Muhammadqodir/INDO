<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

/**
 * Base for API requests: access is checked by route middleware
 * (`can:manage`, `can:view,project`), field names come from lang/x/fields.php.
 */
abstract class ApiRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /** @return array<string, string> */
    public function attributes(): array
    {
        return __('fields');
    }

    /** `sometimes` on updates (PUT/PATCH), `required` on create. */
    protected function req(): string
    {
        return $this->isMethod('POST') ? 'required' : 'sometimes';
    }
}
