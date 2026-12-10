<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class UpdateTest extends TestCase
{
    use RefreshDatabase;

    public function test_progress_update_with_photos_reaches_the_client(): void
    {
        Storage::fake();
        $client = User::factory()->client()->create();
        $project = Project::factory()->for_clients($client)->withStages()->create();
        $roof = $project->stages()->where('name', 'Tom yopish')->first();
        $roof->update(['progress' => 55]);
        Sanctum::actingAs(User::factory()->manager()->create(['name' => 'Dilshod Saidov']));

        $this->post("/api/v1/projects/{$project->id}/updates", [
            'stage_id' => $roof->id, 'progress' => 70,
            'body' => 'Metall cherepitsa yotqizish boshlandi, janubiy tomon tayyor.',
            'photos' => [UploadedFile::fake()->image('a.jpg'), UploadedFile::fake()->image('b.jpg')],
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('progress_from', 55)
            ->assertJsonPath('progress_to', 70)
            ->assertJsonCount(2, 'photos');

        $this->assertSame(70, $roof->fresh()->progress);

        // Progress only, no notification.
        $this->postJson("/api/v1/projects/{$project->id}/updates", ['stage_id' => $roof->id, 'progress' => 75, 'notify' => false])->assertCreated();
        $this->postJson("/api/v1/projects/{$project->id}/updates", [])->assertUnprocessable();

        Sanctum::actingAs($client);
        $this->getJson("/api/v1/projects/{$project->id}/updates")
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.1.author.name', 'Dilshod Saidov')
            ->assertJsonPath('data.1.stage_name', 'Tom yopish');
        $this->getJson("/api/v1/projects/{$project->id}")
            ->assertJsonPath('current_stage.name', 'Tom yopish')
            ->assertJsonPath('current_stage.number', 4);
        $this->getJson('/api/v1/notifications', ['Accept-Language' => 'uz'])
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Yangi xabar: Tom yopish');
    }
}
