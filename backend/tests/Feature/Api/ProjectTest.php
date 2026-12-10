<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProjectTest extends TestCase
{
    use RefreshDatabase;

    public function test_manager_creates_project_with_default_stages_and_clients(): void
    {
        $manager = User::factory()->manager()->create();
        $aziz = User::factory()->client()->create(['login' => 'aziz']);
        Sanctum::actingAs($manager);

        $this->postJson('/api/v1/projects', [
            'name' => 'Qibray hovli uyi', 'type' => 'house', 'area' => 280,
            'starts_on' => '2026-03-14', 'handover_on' => '2027-04-15', 'client_ids' => [$aziz->id],
        ])
            ->assertCreated()
            ->assertJsonPath('name', 'Qibray hovli uyi')
            ->assertJsonPath('status', 'design')
            ->assertJsonPath('stages_count', 7)
            ->assertJsonPath('manager.id', $manager->id)
            ->assertJsonPath('clients.0.id', $aziz->id)
            ->assertJsonPath('finance.estimate_total', 0);
    }

    public function test_clients_see_only_their_projects(): void
    {
        $aziz = User::factory()->client()->create();
        $mine = Project::factory()->for_clients($aziz)->withStages()->create();
        $other = Project::factory()->create();
        Sanctum::actingAs($aziz);

        $this->getJson('/api/v1/projects')->assertOk()->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $mine->id);
        $this->getJson("/api/v1/projects/{$mine->id}")->assertOk()->assertJsonPath('finance.cash_balance', null);
        $this->getJson("/api/v1/projects/{$other->id}")->assertForbidden();
        $this->getJson("/api/v1/projects/{$other->id}/files")->assertForbidden();
    }

    public function test_clients_cannot_change_anything(): void
    {
        $aziz = User::factory()->client()->create();
        $project = Project::factory()->for_clients($aziz)->withStages()->create();
        Sanctum::actingAs($aziz);

        $this->postJson('/api/v1/projects', ['name' => 'x', 'type' => 'house'])->assertForbidden();
        $this->putJson("/api/v1/projects/{$project->id}", ['name' => 'x'])->assertForbidden();
        $this->postJson("/api/v1/projects/{$project->id}/updates", ['body' => 'x'])->assertForbidden();
        $this->postJson("/api/v1/projects/{$project->id}/payments", ['title' => 'x', 'amount' => 1])->assertForbidden();
        $this->getJson('/api/v1/users')->assertForbidden();
        $this->getJson('/api/v1/dashboard')->assertForbidden();
    }

    public function test_manager_list_filters_and_shows_stats(): void
    {
        Sanctum::actingAs(User::factory()->manager()->create());
        $project = Project::factory()->withStages()->create(['name' => 'Qibray']);
        Project::factory()->create(['status' => 'completed', 'name' => 'Zangiota']);
        $stage = $project->stages()->first();
        $stage->update(['progress' => 70]);
        $project->estimateLines()->create(['stage_id' => $stage->id, 'name' => 'a', 'type' => 'other', 'quantity' => 1, 'unit_price' => 1000, 'amount' => 1000]);
        $project->payments()->create(['title' => 'Avans', 'amount' => 500, 'status' => 'paid', 'paid_amount' => 500, 'paid_on' => '2026-01-01', 'method' => 'cash']);

        $this->getJson('/api/v1/projects?status=active')->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.progress', 10)
            ->assertJsonPath('data.0.paid_percent', 50)
            ->assertJsonPath('data.0.current_stage.name', 'Loyihalash va arxitektura');
        $this->getJson('/api/v1/projects?q=Zangi')->assertJsonCount(1, 'data')->assertJsonPath('data.0.name', 'Zangiota');
        $this->getJson('/api/v1/dashboard')->assertOk()->assertJsonPath('projects_active', 1);
    }

    public function test_updating_clients_and_deleting_project_with_its_files(): void
    {
        Storage::fake();
        Sanctum::actingAs(User::factory()->manager()->create());
        $a = User::factory()->client()->create();
        $b = User::factory()->client()->create();
        $project = Project::factory()->for_clients($a)->create();

        $this->putJson("/api/v1/projects/{$project->id}", ['client_ids' => [$b->id], 'status' => 'paused'])
            ->assertOk()->assertJsonCount(1, 'clients')->assertJsonPath('clients.0.id', $b->id)->assertJsonPath('status', 'paused');

        $this->post("/api/v1/projects/{$project->id}/files", [
            'title' => 'Reja', 'category' => 'plan', 'file' => UploadedFile::fake()->create('reja.pdf', 10, 'application/pdf'),
        ], ['Accept' => 'application/json'])->assertCreated();
        $this->assertNotEmpty(Storage::allFiles($project->storageDir()));

        $this->deleteJson("/api/v1/projects/{$project->id}")->assertOk();
        $this->assertModelMissing($project);
        $this->assertEmpty(Storage::allFiles($project->storageDir()));
    }

    public function test_stages_can_be_added_edited_and_reordered(): void
    {
        Sanctum::actingAs(User::factory()->manager()->create());
        $project = Project::factory()->withStages()->create();
        $ids = $project->stages()->pluck('id')->all();

        $new = $this->postJson("/api/v1/projects/{$project->id}/stages", ['name' => 'Qo‘shimcha'])->assertCreated()->json('id');
        $this->putJson("/api/v1/stages/{$new}", ['progress' => 40, 'starts_on' => '2027-01-01', 'ends_on' => '2027-02-01'])
            ->assertOk()->assertJsonPath('progress', 40);
        $this->putJson("/api/v1/projects/{$project->id}/stages/order", ['ids' => [$new, ...$ids]])
            ->assertOk()->assertJsonPath('data.0.id', $new);
        $this->deleteJson("/api/v1/stages/{$new}")->assertOk();
        $this->assertSame(7, $project->stages()->count());
    }
}
