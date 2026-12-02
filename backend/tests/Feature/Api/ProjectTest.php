<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProjectTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();

        $this->admin = User::factory()->admin()->create();
    }

    public function test_admin_creates_project_with_foremen(): void
    {
        Sanctum::actingAs($this->admin);
        [$a, $b] = User::factory()->foreman()->count(2)->create();

        $this->postJson('/api/v1/projects', [
            'name' => 'Yunusobod Residence',
            'address' => 'Toshkent',
            'status' => 'construction',
            'foreman_ids' => [$a->id, $b->id],
        ])
            ->assertCreated()
            ->assertJsonPath('name', 'Yunusobod Residence')
            ->assertJsonPath('status', 'construction')
            ->assertJsonPath('files_count', 0)
            ->assertJsonPath('cover_url', null)
            ->assertJsonCount(2, 'foremen');

        $this->assertSame($this->admin->id, Project::first()->created_by);
    }

    public function test_create_validates_and_rejects_non_foremen(): void
    {
        Sanctum::actingAs($this->admin);

        $this->postJson('/api/v1/projects', [
            'status' => 'flying',
            'foreman_ids' => [$this->admin->id],
        ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'status', 'foreman_ids.0']);
    }

    public function test_admin_sees_all_projects_and_foreman_only_assigned(): void
    {
        $foreman = User::factory()->foreman()->create();
        $mine = Project::factory()->create(['name' => 'Mine']);
        $mine->foremen()->attach($foreman);
        Project::factory()->count(2)->create();

        Sanctum::actingAs($this->admin);
        $this->getJson('/api/v1/projects')->assertOk()->assertJsonCount(3, 'data');
        $this->getJson('/api/v1/projects?search=mine')->assertJsonCount(1, 'data');

        Sanctum::actingAs($foreman);
        $this->getJson('/api/v1/projects')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'Mine');
    }

    public function test_list_reports_stage_counts_ignoring_status_filter(): void
    {
        Project::factory()->count(2)->create(['status' => 'construction']);
        Project::factory()->create(['status' => 'ready']);

        Sanctum::actingAs($this->admin);
        $this->getJson('/api/v1/projects?status=ready')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('meta.stage_counts', [
                'design' => 0,
                'approval' => 0,
                'construction' => 2,
                'finishing' => 0,
                'ready' => 1,
            ]);
    }

    public function test_foreman_cannot_open_or_change_other_projects(): void
    {
        $foreman = User::factory()->foreman()->create();
        $mine = Project::factory()->create();
        $mine->foremen()->attach($foreman);
        $other = Project::factory()->create();
        Sanctum::actingAs($foreman);

        $this->getJson("/api/v1/projects/{$mine->id}")->assertOk();
        $this->getJson("/api/v1/projects/{$other->id}")->assertForbidden();
        $this->postJson('/api/v1/projects', ['name' => 'X'])->assertForbidden();
        $this->patchJson("/api/v1/projects/{$mine->id}", ['name' => 'X'])->assertForbidden();
        $this->putJson("/api/v1/projects/{$mine->id}/foremen", ['foreman_ids' => []])->assertForbidden();
        $this->deleteJson("/api/v1/projects/{$mine->id}")->assertForbidden();
    }

    public function test_admin_updates_project_and_reassigns_foremen(): void
    {
        Sanctum::actingAs($this->admin);
        [$a, $b] = User::factory()->foreman()->count(2)->create();
        $project = Project::factory()->create();
        $project->foremen()->attach($a);

        $this->patchJson("/api/v1/projects/{$project->id}", ['status' => 'finishing'])
            ->assertOk()
            ->assertJsonPath('status', 'finishing')
            ->assertJsonCount(1, 'foremen');

        $this->putJson("/api/v1/projects/{$project->id}/foremen", ['foreman_ids' => [$b->id]])
            ->assertOk()
            ->assertJsonCount(1, 'foremen')
            ->assertJsonPath('foremen.0.id', $b->id);

        $this->putJson("/api/v1/projects/{$project->id}/foremen", ['foreman_ids' => []])
            ->assertOk()
            ->assertJsonCount(0, 'foremen');
    }

    public function test_admin_deletes_project(): void
    {
        Sanctum::actingAs($this->admin);
        $project = Project::factory()->create();

        $this->deleteJson("/api/v1/projects/{$project->id}")->assertOk();

        $this->assertModelMissing($project);
    }
}
