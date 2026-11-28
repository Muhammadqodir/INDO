<?php

namespace App\Policies;

use App\Models\Project;
use App\Models\User;

/**
 * Admins manage everything. Foremen (prorabs) can only open projects they
 * are assigned to, together with their files and version history.
 */
class ProjectPolicy
{
    public function viewAny(User $actor): bool
    {
        return true;
    }

    public function view(User $actor, Project $project): bool
    {
        return $actor->isAdmin() || $project->isAssigned($actor);
    }

    public function create(User $actor): bool
    {
        return $actor->isAdmin();
    }

    public function update(User $actor, Project $project): bool
    {
        return $actor->isAdmin();
    }

    public function delete(User $actor, Project $project): bool
    {
        return $actor->isAdmin();
    }

    /** Upload, rename, re-version and delete project files. */
    public function manageFiles(User $actor, Project $project): bool
    {
        return $actor->isAdmin();
    }

    public function assignForemen(User $actor, Project $project): bool
    {
        return $actor->isAdmin();
    }
}
