<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\ProjectFile;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ProjectFileTest extends TestCase
{
    use RefreshDatabase;

    private User $admin;

    private User $foreman;

    private Project $project;

    protected function setUp(): void
    {
        parent::setUp();

        Storage::fake('local');
        $this->admin = User::factory()->admin()->create(['name' => 'Admin']);
        $this->foreman = User::factory()->foreman()->create();
        $this->project = Project::factory()->create();
        $this->project->foremen()->attach($this->foreman);
    }

    private function upload(string $name = 'facade.png', string $category = 'render', array $extra = []): int
    {
        Sanctum::actingAs($this->admin);

        return $this->post("/api/v1/projects/{$this->project->id}/files", [
            'file' => UploadedFile::fake()->image($name, 40, 30),
            'category' => $category,
            ...$extra,
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->json('id');
    }

    public function test_admin_uploads_file_as_version_one(): void
    {
        Sanctum::actingAs($this->admin);

        $response = $this->post("/api/v1/projects/{$this->project->id}/files", [
            'file' => UploadedFile::fake()->create('Structure KR-1.pdf', 120, 'application/pdf'),
            'category' => 'structure',
            'note' => 'Initial issue',
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('name', 'Structure KR-1')
            ->assertJsonPath('category', 'structure')
            ->assertJsonPath('versions_count', 1)
            ->assertJsonPath('latest.version', 1)
            ->assertJsonPath('latest.original_name', 'Structure KR-1.pdf')
            ->assertJsonPath('latest.extension', 'pdf')
            ->assertJsonPath('latest.note', 'Initial issue')
            ->assertJsonPath('latest.uploaded_by.name', 'Admin');

        $file = ProjectFile::findOrFail($response->json('id'));
        Storage::disk('local')->assertExists($file->latestVersion->path);
    }

    public function test_new_version_keeps_history(): void
    {
        $id = $this->upload();

        $this->post("/api/v1/projects/{$this->project->id}/files/{$id}/versions", [
            'file' => UploadedFile::fake()->image('facade-v2.jpg'),
            'note' => 'Colors changed',
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('versions_count', 2)
            ->assertJsonPath('latest.version', 2)
            ->assertJsonPath('versions.0.version', 2)
            ->assertJsonPath('versions.0.note', 'Colors changed')
            ->assertJsonPath('versions.1.version', 1);
    }

    public function test_foreman_sees_files_and_history_of_own_project_only(): void
    {
        $id = $this->upload();
        $this->upload('plan.png', 'schema');
        $other = Project::factory()->create();

        Sanctum::actingAs($this->foreman);

        $this->getJson("/api/v1/projects/{$this->project->id}/files")
            ->assertOk()
            ->assertJsonCount(2, 'data');
        $this->getJson("/api/v1/projects/{$this->project->id}/files?category=schema")
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.name', 'plan');
        $this->getJson("/api/v1/projects/{$this->project->id}/files/{$id}")
            ->assertOk()
            ->assertJsonCount(1, 'versions');

        $this->getJson("/api/v1/projects/{$other->id}/files")->assertForbidden();
    }

    public function test_project_list_shows_latest_render_as_cover(): void
    {
        $this->upload();
        Sanctum::actingAs($this->foreman);

        $cover = $this->getJson('/api/v1/projects')->assertOk()->json('data.0.cover_url');

        $this->assertNotNull($cover);
        $this->assertStringContainsString('/api/v1/downloads/', $cover);
        $this->assertSame(1, $this->getJson('/api/v1/projects')->json('data.0.files_count'));
    }

    public function test_foreman_cannot_upload_rename_or_delete(): void
    {
        $id = $this->upload();
        Sanctum::actingAs($this->foreman);
        $base = "/api/v1/projects/{$this->project->id}/files";

        $this->post($base, ['file' => UploadedFile::fake()->image('x.png'), 'category' => 'render'], ['Accept' => 'application/json'])
            ->assertForbidden();
        $this->post("{$base}/{$id}/versions", ['file' => UploadedFile::fake()->image('x.png')], ['Accept' => 'application/json'])
            ->assertForbidden();
        $this->patchJson("{$base}/{$id}", ['name' => 'x'])->assertForbidden();
        $this->deleteJson("{$base}/{$id}")->assertForbidden();
    }

    public function test_file_must_belong_to_the_project_in_url(): void
    {
        $id = $this->upload();
        $other = Project::factory()->create();
        $other->foremen()->attach($this->foreman);
        Sanctum::actingAs($this->foreman);

        $this->getJson("/api/v1/projects/{$other->id}/files/{$id}")->assertNotFound();
    }

    public function test_upload_validation(): void
    {
        Sanctum::actingAs($this->admin);

        $this->post("/api/v1/projects/{$this->project->id}/files", [
            'file' => UploadedFile::fake()->create('evil.php', 1, 'text/x-php'),
            'category' => 'nope',
        ], ['Accept' => 'application/json'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['file', 'category']);
    }

    public function test_signed_link_downloads_and_unsigned_is_rejected(): void
    {
        $id = $this->upload();
        Sanctum::actingAs($this->foreman);
        $latest = $this->getJson("/api/v1/projects/{$this->project->id}/files/{$id}")->json('latest');

        $this->app['auth']->forgetGuards();

        $this->get($latest['url'])
            ->assertOk()
            ->assertHeader('Content-Type', 'image/png')
            ->assertHeader('X-Content-Type-Options', 'nosniff');
        $this->assertStringStartsWith('attachment', $this->get($latest['download_url'])->headers->get('Content-Disposition'));
        $this->get("/api/v1/downloads/{$latest['id']}")->assertForbidden();
    }

    public function test_admin_renames_and_deletes_file(): void
    {
        $id = $this->upload();
        $path = ProjectFile::findOrFail($id)->latestVersion->path;
        $base = "/api/v1/projects/{$this->project->id}/files/{$id}";

        $this->patchJson($base, ['name' => 'Main facade', 'category' => 'other'])
            ->assertOk()
            ->assertJsonPath('name', 'Main facade')
            ->assertJsonPath('category', 'other');

        $this->deleteJson($base)->assertOk();

        $this->assertDatabaseMissing('project_files', ['id' => $id]);
        Storage::disk('local')->assertMissing($path);
    }

    public function test_deleting_project_removes_its_files(): void
    {
        $id = $this->upload();
        $path = ProjectFile::findOrFail($id)->latestVersion->path;

        $this->deleteJson("/api/v1/projects/{$this->project->id}")->assertOk();

        Storage::disk('local')->assertMissing($path);
        $this->assertDatabaseCount('project_file_versions', 0);
    }
}
