<?php

namespace App\Http\Requests\Users;

use App\Enums\UserRole;
use App\Http\Requests\ApiRequest;
use Illuminate\Validation\Rule;

class SaveUserRequest extends ApiRequest
{
    protected function prepareForValidation(): void
    {
        if ($this->has('login')) {
            $this->merge(['login' => mb_strtolower(trim((string) $this->input('login')))]);
        }
    }

    /** @return array<string, mixed> */
    public function rules(): array
    {
        $user = $this->route('user');

        return [
            'name' => [$this->req(), 'string', 'max:255'],
            'login' => [$this->req(), 'string', 'min:3', 'max:64', 'regex:/^[a-z0-9._-]+$/', Rule::unique('users', 'login')->ignore($user)],
            'phone' => ['nullable', 'string', 'max:32'],
            'role' => [$this->req(), Rule::enum(UserRole::class)],
            'password' => [$user ? 'prohibited' : 'required', 'string', 'min:8', 'max:255'],
            'is_active' => ['sometimes', 'boolean'],
            'project_ids' => ['sometimes', 'array'],
            'project_ids.*' => ['integer', 'exists:projects,id'],
        ];
    }
}
