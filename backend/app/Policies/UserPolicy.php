<?php

namespace App\Policies;

use App\Models\User;
use Illuminate\Auth\Access\Response;

/**
 * Only admins manage accounts.
 */
class UserPolicy
{
    public function viewAny(User $actor): bool
    {
        return $actor->isAdmin();
    }

    public function view(User $actor, User $user): bool
    {
        return $actor->isAdmin() || $actor->is($user);
    }

    public function create(User $actor): bool
    {
        return $actor->isAdmin();
    }

    public function update(User $actor, User $user): bool
    {
        return $actor->isAdmin();
    }

    public function delete(User $actor, User $user): Response
    {
        if (! $actor->isAdmin()) {
            return Response::deny();
        }

        return $actor->is($user)
            ? Response::deny(__('messages.users.cannot_delete_self'))
            : Response::allow();
    }
}
