<?php

namespace Tests\Feature\Api;

use App\Models\Project;
use App\Models\Stage;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class FinanceTest extends TestCase
{
    use RefreshDatabase;

    private User $manager;

    private User $client;

    private Project $project;

    private Stage $roof;

    protected function setUp(): void
    {
        parent::setUp();
        Storage::fake();
        $this->manager = User::factory()->manager()->create();
        $this->client = User::factory()->client()->create();
        $this->project = Project::factory()->for_clients($this->client)->withStages()->create();
        $this->roof = $this->project->stages()->where('name', 'Tom yopish')->first();
    }

    /** @return list<array<string, mixed>> */
    private function lines(array $extra = []): array
    {
        return [
            ['name' => 'Metall cherepitsa', 'type' => 'material', 'unit' => 'm²', 'quantity' => 320, 'unit_price' => 150000],
            ['name' => 'Tom yopish ishlari', 'type' => 'labor', 'unit' => 'm²', 'quantity' => 300, 'unit_price' => 150000],
            ...$extra,
        ];
    }

    public function test_saving_the_smeta_creates_versions_and_keeps_line_ids(): void
    {
        Sanctum::actingAs($this->manager);
        $url = "/api/v1/projects/{$this->project->id}/estimate";

        $first = $this->putJson($url, ['note' => 'Dastlabki', 'stages' => [['id' => $this->roof->id, 'lines' => $this->lines()]]])
            ->assertOk()->assertJsonPath('version', 1)->assertJsonPath('total', 93000000);
        $roof = collect($first->json('stages'))->firstWhere('id', $this->roof->id);
        $tile = $roof['lines'][0];
        $this->assertSame(48000000, $tile['amount']);

        // v2: keep the tile line (edited), drop labor, add a crane line.
        $this->putJson($url, ['stages' => [['id' => $this->roof->id, 'lines' => [
            [...$tile, 'quantity' => 330],
            ['name' => 'Kran', 'type' => 'equipment', 'unit' => 'kun', 'quantity' => 2, 'unit_price' => 3150000],
        ]]]])->assertOk()->assertJsonPath('version', 2)->assertJsonPath('total', 49500000 + 6300000);

        $this->assertDatabaseHas('estimate_lines', ['id' => $tile['id'], 'quantity' => 330, 'deleted_at' => null]);
        $this->assertSoftDeleted('estimate_lines', ['name' => 'Tom yopish ishlari']);

        $this->getJson("$url/versions")->assertJsonCount(2, 'data')->assertJsonPath('data.0.number', 2);
        $this->getJson("$url/versions/1")->assertOk()->assertJsonPath('total', 93000000);

        Sanctum::actingAs($this->client);
        $this->getJson($url)->assertOk()->assertJsonPath('version', 2);
        $this->putJson($url, ['stages' => []])->assertForbidden();
    }

    public function test_expenses_compute_amount_link_to_lines_and_respect_visibility(): void
    {
        Sanctum::actingAs($this->manager);
        $this->putJson("/api/v1/projects/{$this->project->id}/estimate", ['stages' => [['id' => $this->roof->id, 'lines' => $this->lines()]]]);
        $line = $this->roof->lines()->first();

        $this->post("/api/v1/projects/{$this->project->id}/expenses", [
            'title' => 'Metall cherepitsa', 'type' => 'material', 'estimate_line_id' => $line->id,
            'quantity' => 320, 'unit' => 'm²', 'unit_price' => 150000, 'spent_on' => '2026-12-05',
            'supplier' => '«Tom-Market» MChJ', 'receipt' => UploadedFile::fake()->image('chek.jpg'),
        ], ['Accept' => 'application/json'])
            ->assertCreated()
            ->assertJsonPath('amount', 48000000)
            ->assertJsonPath('stage_id', $this->roof->id)
            ->assertJsonPath('line_name', 'Metall cherepitsa');

        $hidden = $this->postJson("/api/v1/projects/{$this->project->id}/expenses", [
            'title' => 'Ichki transport', 'type' => 'transport', 'amount' => 400000, 'spent_on' => '2026-11-27', 'visible_to_client' => false,
        ])->assertCreated()->json('id');

        $this->getJson("/api/v1/projects/{$this->project->id}/finance")
            ->assertJsonPath('spent', 48400000)
            ->assertJsonPath('cash_balance', -48400000);
        $this->getJson("/api/v1/projects/{$this->project->id}/estimate")
            ->assertJsonPath('stages.3.lines.0.spent', 48000000);
        $this->assertSame(1, $this->client->notifications()->count());

        Sanctum::actingAs($this->client);
        $this->getJson("/api/v1/projects/{$this->project->id}/expenses")
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.title', 'Metall cherepitsa')
            ->assertJsonPath('meta.total', 1);
        $this->getJson("/api/v1/projects/{$this->project->id}/finance")
            ->assertJsonPath('spent', 48000000)
            ->assertJsonPath('cash_balance', null);
        $this->putJson("/api/v1/expenses/{$hidden}", ['visible_to_client' => true])->assertForbidden();

        Sanctum::actingAs($this->manager);
        $this->post("/api/v1/expenses/{$hidden}", ['_method' => 'PUT', 'quantity' => 2, 'unit_price' => 300000], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('amount', 600000);
    }

    public function test_payment_schedule_and_receiving_money(): void
    {
        Sanctum::actingAs($this->manager);
        $this->putJson("/api/v1/projects/{$this->project->id}/estimate", ['stages' => [['id' => $this->roof->id, 'lines' => $this->lines()]]]);
        $first = $this->postJson("/api/v1/projects/{$this->project->id}/payments", ['title' => 'Avans', 'due_on' => '2026-03-12', 'amount' => 40000000])
            ->assertCreated()->assertJsonPath('status', 'planned')->json('id');
        $this->postJson("/api/v1/projects/{$this->project->id}/payments", ['title' => '2-to‘lov', 'due_on' => '2026-05-15', 'amount' => 53000000]);

        $this->post("/api/v1/payments/{$first}/pay", [
            'paid_amount' => 40000000, 'paid_on' => '2026-03-12', 'method' => 'bank',
            'receipt' => UploadedFile::fake()->create('kvitansiya.pdf', 10, 'application/pdf'),
        ], ['Accept' => 'application/json'])
            ->assertOk()->assertJsonPath('status', 'paid')->assertJsonPath('method', 'bank');

        $this->getJson("/api/v1/projects/{$this->project->id}/finance")
            ->assertJsonPath('estimate_total', 93000000)
            ->assertJsonPath('paid', 40000000)
            ->assertJsonPath('due', 53000000)
            ->assertJsonPath('paid_percent', 43)
            ->assertJsonPath('next_payment.title', '2-to‘lov');

        Sanctum::actingAs($this->client);
        $this->getJson("/api/v1/projects/{$this->project->id}/payments", ['Accept-Language' => 'ru'])
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.receipt_url', fn ($u) => str_contains($u, 'signature='));
        $this->getJson('/api/v1/notifications', ['Accept-Language' => 'ru'])
            ->assertJsonPath('data.0.title', 'Платёж получен')
            ->assertJsonPath('data.0.body', 'Avans — 40 000 000 сум.');
    }

    public function test_payment_reminder_is_sent_once(): void
    {
        $this->project->payments()->create(['title' => '5-to‘lov', 'due_on' => now()->addDays(6)->toDateString(), 'amount' => 250000000]);
        $this->project->payments()->create(['title' => '6-to‘lov', 'due_on' => now()->addDays(60)->toDateString(), 'amount' => 1]);

        $this->artisan('indo:payment-reminders')->assertSuccessful();
        $this->artisan('indo:payment-reminders')->assertSuccessful();

        $this->assertSame(1, $this->client->notifications()->count());
        Sanctum::actingAs($this->client);
        $this->getJson('/api/v1/notifications', ['Accept-Language' => 'uz'])
            ->assertJsonPath('unread', 1)
            ->assertJsonPath('data.0.title', 'To‘lov muddati yaqin')
            ->assertJsonPath('data.0.link.screen', 'finance');
        $this->postJson('/api/v1/notifications/read-all')->assertJsonPath('unread', 0);
    }
}
