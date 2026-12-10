<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class UserTest extends TestCase
{
    use RefreshDatabase;

    public function test_manager_adds_client_with_temporary_password_who_must_change_it(): void
    {
        $manager = User::factory()->manager()->create();
        $project = Project::factory()->create();
        Sanctum::actingAs($manager);

        $this->postJson('/api/v1/users', [
            'name' => 'Aziz Karimov', 'login' => ' Aziz ', 'phone' => '+998 90 123 45 67',
            'role' => 'client', 'password' => 'vaqtinchalik', 'project_ids' => [$project->id],
        ])->assertCreated()
            ->assertJsonPath('login', 'aziz')
            ->assertJsonPath('must_change_password', true)
            ->assertJsonPath('projects.0.id', $project->id);

        $this->getJson('/api/v1/users?role=client')->assertJsonCount(1, 'data')->assertJsonPath('counts.manager', 1);

        $token = $this->postJson('/api/v1/auth/login', ['login' => 'aziz', 'password' => 'vaqtinchalik'])
            ->assertOk()->assertJsonPath('user.must_change_password', true)->json('token');

        $this->app['auth']->forgetGuards();
        $this->withToken($token)->putJson('/api/v1/auth/password', [
            'current_password' => 'wrong', 'password' => 'yangiparol1', 'password_confirmation' => 'yangiparol1',
        ])->assertUnprocessable()->assertJsonValidationErrors('current_password');
        $this->withToken($token)->putJson('/api/v1/auth/password', [
            'current_password' => 'vaqtinchalik', 'password' => 'yangiparol1', 'password_confirmation' => 'yangiparol1',
        ])->assertOk()->assertJsonPath('must_change_password', false);
    }

    public function test_deactivate_and_reset_password(): void
    {
        $manager = User::factory()->manager()->create();
        $client = User::factory()->client()->create();
        $client->createToken('phone');
        Sanctum::actingAs($manager);

        $this->postJson("/api/v1/users/{$client->id}/password", ['password' => 'yangivaqtincha'])
            ->assertOk()->assertJsonPath('must_change_password', true);
        $this->assertCount(0, $client->tokens()->get());

        $this->deleteJson("/api/v1/users/{$client->id}")->assertOk();
        $this->assertFalse($client->fresh()->is_active);

        $this->deleteJson("/api/v1/users/{$manager->id}")->assertUnprocessable();
        $this->putJson("/api/v1/users/{$manager->id}", ['role' => 'client'])->assertUnprocessable();
        $this->putJson("/api/v1/users/{$manager->id}", ['phone' => '+998 90 000 00 00'])->assertOk();
    }
}
