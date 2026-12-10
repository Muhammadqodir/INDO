<?php

namespace App\Http\Resources;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Minimal user shape for authors, managers and project members.
 *
 * @mixin User
 */
class PersonResource extends JsonResource
{
    /** @return array<string, mixed> */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'name' => $this->name,
            'login' => $request->user()?->isManager() ? $this->login : null,
            'phone' => $this->phone,
            'role' => $this->role->value,
        ];
    }
}
