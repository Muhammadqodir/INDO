<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Auth\ChangePasswordRequest;
use App\Http\Requests\Auth\LoginRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * Exchange login + password for a Sanctum bearer token.
     */
    public function login(LoginRequest $request): JsonResponse
    {
        $user = User::query()->where('login', $request->validated('login'))->first();

        if (! $user || ! Hash::check($request->validated('password'), $user->password)) {
            throw ValidationException::withMessages(['login' => __('messages.auth.failed')]);
        }

        if (! $user->is_active) {
            throw ValidationException::withMessages(['login' => __('messages.auth.inactive')]);
        }

        $user->forceFill(['last_login_at' => now()])->save();

        $token = $user->createToken($request->validated('device_name') ?? 'app');

        return response()->json([
            'token' => $token->plainTextToken,
            'token_type' => 'Bearer',
            'user' => new UserResource($user),
        ]);
    }

    public function me(Request $request): UserResource
    {
        return new UserResource($request->user()->load('projects:id,name'));
    }

    /**
     * Changes the own password (required after a temporary one) and signs
     * out the other devices.
     */
    public function changePassword(ChangePasswordRequest $request): UserResource
    {
        $user = $request->user();
        $user->update(['password' => $request->validated('password'), 'must_change_password' => false]);
        $user->tokens()->whereKeyNot($user->currentAccessToken()->getKey())->delete();

        return new UserResource($user->load('projects:id,name'));
    }

    /**
     * Revoke only the token used for this request (this device).
     */
    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => __('messages.auth.logged_out')]);
    }
}
