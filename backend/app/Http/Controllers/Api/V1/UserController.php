<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Users\ResetPasswordRequest;
use App\Http\Requests\Users\SaveUserRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\DB;

/** People: clients and managers (managers only). */
class UserController extends Controller
{
    public function index(Request $request): AnonymousResourceCollection
    {
        $users = User::query()
            ->with('projects:id,name')
            ->when($request->query('role'), fn ($q, $r) => $q->where('role', $r))
            ->when($request->query('q'), function ($q, $term) {
                $like = '%'.$term.'%';
                $q->where(fn ($w) => $w->where('name', 'like', $like)->orWhere('phone', 'like', $like)->orWhere('login', 'like', $like));
            })
            ->orderByDesc('is_active')->orderBy('name')
            ->get();

        return UserResource::collection($users)->additional(['counts' => [
            'client' => User::query()->where('role', 'client')->count(),
            'manager' => User::query()->where('role', 'manager')->count(),
        ]]);
    }

    /** New accounts get a temporary password they must change on first sign-in. */
    public function store(SaveUserRequest $request): UserResource
    {
        $user = DB::transaction(function () use ($request) {
            $user = User::create([...$request->safe()->except('project_ids'), 'must_change_password' => true]);
            $user->projects()->sync($request->validated('project_ids', []));

            return $user;
        });

        return new UserResource($user->load('projects:id,name'));
    }

    public function update(SaveUserRequest $request, User $user): UserResource
    {
        abort_if($request->user()->is($user) && ($request->has('role') && $request->validated('role') !== $user->role->value || $request->has('is_active') && ! $request->boolean('is_active')), 422, __('messages.users.not_yourself'));

        $user->update($request->safe()->except('project_ids'));
        if ($request->has('project_ids')) {
            $user->projects()->sync($request->validated('project_ids'));
        }
        if (! $user->is_active) {
            $user->tokens()->delete();
        }

        return new UserResource($user->load('projects:id,name'));
    }

    public function resetPassword(ResetPasswordRequest $request, User $user): UserResource
    {
        $user->update(['password' => $request->validated('password'), 'must_change_password' => true]);
        $user->tokens()->delete();

        return new UserResource($user->load('projects:id,name'));
    }

    /** Accounts are deactivated, not deleted, so history keeps its authors. */
    public function destroy(Request $request, User $user): JsonResponse
    {
        abort_if($request->user()->is($user), 422, __('messages.users.not_yourself'));
        $user->update(['is_active' => false]);
        $user->tokens()->delete();

        return response()->json(['message' => __('messages.users.deactivated')]);
    }
}
