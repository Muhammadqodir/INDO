<?php

namespace App\Http\Requests\Users;

use App\Http\Requests\ApiRequest;

/** A manager sets a temporary password; the user must change it at next sign-in. */
class ResetPasswordRequest extends ApiRequest
{
    /** @return array<string, mixed> */
    public function rules(): array
    {
        return ['password' => ['required', 'string', 'min:8', 'max:255']];
    }
}
