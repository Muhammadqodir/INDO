<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class FileTest extends TestCase
{
    use RefreshDatabase;

    private User $manager;

    private User $client;

    private Project $project;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake();
        $this->manager = User::factory()->manager()->create();
        $this->client = User::factory()->client()->create();
        $this->project = Project::factory()->for_clients($this->client)->create();
    }

    private function upload(array $data = []): int
    {
        return $this->post("/api/v1/projects/{$this->project->id}/files", [
            'title' => '1-qavat rejasi', 'category' => 'plan', 'note' => 'Dastlabki reja.',
            'file' => UploadedFile::fake()->image('reja.png'), ...$data,
        ], ['Accept' => 'application/json'])->assertCreated()->json('id');
    }

    public function test_files_get_versions_and_old_ones_stay_in_history(): void
    {
        Sanctum::actingAs($this->manager);
        $id = $this->upload();

        $this->post("/api/v1/files/{$id}/versions", [
            'file' => UploadedFile::fake()->create('reja-v2.pdf', 20, 'application/pdf'), 'note' => 'Hammom kengaytirildi.',
        ], ['Accept' => 'application/json'])
            ->assertOk()
            ->assertJsonPath('current.number', 2)
            ->assertJsonPath('current.note', 'Hammom kengaytirildi.')
            ->assertJsonPath('versions_count', 2)
            ->assertJsonCount(2, 'versions');

        Sanctum::actingAs($this->client);
        $this->getJson("/api/v1/files/{$id}")->assertOk()
            ->assertJsonPath('versions.0.number', 2)
            ->assertJsonPath('versions.1.number', 1)
            ->assertJsonPath('versions.1.is_image', true);

        $this->assertSame(2, $this->client->notifications()->count());
        $this->assertSame('file_version', $this->client->notifications()->first()->data['kind']);
    }

    public function test_hidden_files_are_not_shown_to_clients(): void
    {
        Sanctum::actingAs($this->manager);
        $hidden = $this->upload(['is_hidden' => 1, 'title' => 'Ichki hisob']);
        $shown = $this->upload();

        $this->getJson("/api/v1/projects/{$this->project->id}/files")->assertJsonCount(2, 'data');
        $this->assertSame(1, $this->client->notifications()->count());

        Sanctum::actingAs($this->client);
        $this->getJson("/api/v1/projects/{$this->project->id}/files")->assertJsonCount(1, 'data')->assertJsonPath('data.0.id', $shown);
        $this->getJson("/api/v1/files/{$hidden}")->assertNotFound();
        $this->getJson("/api/v1/projects/{$this->project->id}")->assertJsonPath('counts.files', 1)->assertJsonPath('counts.hidden_files', null);

        Sanctum::actingAs($this->manager);
        $this->putJson("/api/v1/files/{$hidden}", ['is_hidden' => false])->assertOk()->assertJsonPath('is_hidden', false);
    }

    public function test_downloads_need_a_valid_signature(): void
    {
        Sanctum::actingAs($this->manager);
        $id = $this->upload();
        $url = $this->getJson("/api/v1/files/{$id}")->json('current.download_url');

        $this->app['auth']->forgetGuards();
        $this->get($url)->assertOk()->assertDownload();
        $this->get(preg_replace('/signature=\w+/', 'signature=bad', $url))->assertForbidden();
    }

    public function test_deleting_a_file_removes_stored_versions(): void
    {
        Sanctum::actingAs($this->manager);
        $id = $this->upload();
        $this->assertNotEmpty(Storage::allFiles($this->project->storageDir()));

        $this->deleteJson("/api/v1/files/{$id}")->assertOk();
        $this->assertEmpty(Storage::allFiles($this->project->storageDir()));
    }
}
