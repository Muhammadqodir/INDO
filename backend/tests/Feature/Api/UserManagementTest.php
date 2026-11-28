<?php

namespace Tests\Feature\Api;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class UserManagementTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();

        $this->admin = User::factory()->admin()->create(['name' => 'Admin']);
    }

    public function test_admin_lists_users_with_filters(): void
    {
        Sanctum::actingAs($this->admin);
        User::factory()->admin()->create(['name' => 'Bobur Admin']);
        User::factory()->foreman()->count(2)->create();

        $this->getJson('/api/v1/users')
            ->assertOk()
            ->assertJsonCount(4, 'data')
            ->assertJsonStructure(['data', 'links', 'meta' => ['current_page', 'total']]);

        $this->getJson('/api/v1/users?role=foreman')->assertJsonCount(2, 'data');
        $this->getJson('/api/v1/users?search=bobur')->assertJsonCount(1, 'data');
    }

    public function test_admin_creates_user(): void
    {
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/v1/users', [
            'name' => 'Sardor Usta',
            'login' => 'Sardor',
            'phone' => '+998 90 123 45 67',
            'role' => 'foreman',
            'password' => 'secret-123',
        ])
            ->assertCreated()
            ->assertJsonPath('login', 'sardor')
            ->assertJsonPath('role', 'foreman')
            ->assertJsonMissingPath('password');

        $this->assertTrue(Hash::check('secret-123', User::where('login', 'sardor')->value('password')));
    }

    public function test_create_validates_input(): void
    {
        Sanctum::actingAs($this->admin);
        User::factory()->create(['login' => 'taken']);

        $this->postJson('/api/v1/users', ['login' => 'taken', 'role' => 'boss', 'password' => '123'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'login', 'role', 'password']);
    }

    public function test_admin_updates_user_and_password_reset_revokes_tokens(): void
    {
        Sanctum::actingAs($this->admin);
        $user = User::factory()->foreman()->create();
        $user->createToken('phone');

        $this->patchJson("/api/v1/users/{$user->id}", ['role' => 'admin', 'password' => 'new-pass-1'])
            ->assertOk()
            ->assertJsonPath('role', 'admin');

        $this->assertSame(0, $user->tokens()->count());
    }

    public function test_update_without_password_keeps_it(): void
    {
        Sanctum::actingAs($this->admin);
        $user = User::factory()->create();

        $this->patchJson("/api/v1/users/{$user->id}", ['name' => 'New Name', 'password' => ''])->assertOk();

        $this->assertTrue(Hash::check('password', $user->fresh()->password));
    }

    public function test_admin_cannot_lock_themselves_out(): void
    {
        Sanctum::actingAs($this->admin);

        $this->patchJson("/api/v1/users/{$this->admin->id}", ['is_active' => false, 'role' => 'foreman'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['is_active', 'role']);

        $this->deleteJson("/api/v1/users/{$this->admin->id}")->assertForbidden();
    }

    public function test_admin_deletes_user(): void
    {
        Sanctum::actingAs($this->admin);
        $user = User::factory()->create();

        $this->deleteJson("/api/v1/users/{$user->id}")->assertOk();

        $this->assertModelMissing($user);
    }

    public function test_foremen_cannot_manage_users(): void
    {
        $actor = User::factory()->foreman()->create();
        $other = User::factory()->create();
        Sanctum::actingAs($actor);

        $this->getJson('/api/v1/users')->assertForbidden();
        $this->postJson('/api/v1/users', [])->assertForbidden();
        $this->patchJson("/api/v1/users/{$other->id}", ['name' => 'x'])->assertForbidden();
        $this->deleteJson("/api/v1/users/{$other->id}")->assertForbidden();
        $this->getJson("/api/v1/users/{$other->id}")->assertForbidden();
        $this->getJson("/api/v1/users/{$actor->id}")->assertOk();
    }
}
