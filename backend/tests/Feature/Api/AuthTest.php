<?php

namespace Tests\Feature\Api;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\RateLimiter;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_log_in_with_login_and_password(): void
    {
        $user = User::factory()->foreman()->create(['login' => 'aziz']);

        $this->postJson('/api/v1/auth/login', ['login' => ' Aziz ', 'password' => 'password'])
            ->assertOk()
            ->assertJsonStructure(['token', 'token_type', 'user' => ['id', 'name', 'login', 'role', 'is_active']])
            ->assertJsonPath('user.role', 'foreman');

        $this->assertNotNull($user->fresh()->last_login_at);
        $this->assertCount(1, $user->tokens);
    }

    public function test_wrong_password_is_rejected_with_localized_message(): void
    {
        User::factory()->create(['login' => 'aziz']);

        $this->postJson('/api/v1/auth/login', ['login' => 'aziz', 'password' => 'nope'], ['Accept-Language' => 'ru'])
            ->assertUnprocessable()
            ->assertJsonPath('errors.login.0', 'Неверный логин или пароль.');

        $this->postJson('/api/v1/auth/login', ['login' => 'aziz', 'password' => 'nope'], ['Accept-Language' => 'uz'])
            ->assertJsonPath('errors.login.0', 'Login yoki parol noto‘g‘ri.');
    }

    public function test_inactive_user_cannot_log_in(): void
    {
        User::factory()->inactive()->create(['login' => 'aziz']);

        $this->postJson('/api/v1/auth/login', ['login' => 'aziz', 'password' => 'password'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('login');
    }

    public function test_login_is_throttled(): void
    {
        RateLimiter::clear('aziz|127.0.0.1');
        User::factory()->create(['login' => 'aziz']);

        foreach (range(1, 5) as $_) {
            $this->postJson('/api/v1/auth/login', ['login' => 'aziz', 'password' => 'nope']);
        }

        $this->postJson('/api/v1/auth/login', ['login' => 'aziz', 'password' => 'password'])
            ->assertTooManyRequests();
    }

    public function test_me_returns_current_user(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $this->withToken($token)->getJson('/api/v1/auth/me')
            ->assertOk()
            ->assertJsonPath('id', $user->id);
    }

    public function test_guest_gets_401(): void
    {
        $this->getJson('/api/v1/auth/me')->assertUnauthorized();
    }

    public function test_logout_revokes_only_current_token(): void
    {
        $user = User::factory()->create();
        $phone = $user->createToken('phone')->plainTextToken;
        $user->createToken('tablet');

        $this->withToken($phone)->postJson('/api/v1/auth/logout')->assertOk();

        $this->assertSame(['tablet'], $user->tokens()->pluck('name')->all());
    }

    public function test_token_of_disabled_user_stops_working(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;
        $user->update(['is_active' => false]);

        $this->withToken($token)->getJson('/api/v1/auth/me')->assertForbidden();
    }
}
