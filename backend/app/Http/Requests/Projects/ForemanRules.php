<?php

namespace App\Http\Requests\Projects;

use App\Enums\UserRole;
use Illuminate\Validation\Rule;

trait ForemanRules
{
    /**
     * @return array<string, mixed>
     */
    protected function foremanRules(string $presence = 'sometimes'): array
    {
        return [
            'foreman_ids' => [$presence, 'array', 'max:50'],
            'foreman_ids.*' => [
                'integer',
                'distinct',
                Rule::exists('users', 'id')->where('role', UserRole::Foreman->value),
            ],
        ];
    }
}
