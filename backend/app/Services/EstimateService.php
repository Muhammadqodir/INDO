<?php

namespace App\Services;

use App\Models\EstimateLine;
use App\Models\EstimateVersion;
use App\Models\Project;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class EstimateService
{
    /**
     * Applies the edited smeta and records it as the next version.
     * Line ids are stable across versions so expenses stay linked; lines of
     * the given stages that are left out are soft-deleted.
     *
     * @param  list<array{id: int, lines: list<array<string, mixed>>}>  $stages
     */
    public function save(Project $project, array $stages, ?string $note, User $author): EstimateVersion
    {
        return DB::transaction(function () use ($project, $stages, $note, $author) {
            foreach ($stages as $stage) {
                $keep = [];
                foreach (array_values($stage['lines']) as $i => $row) {
                    $quantity = (float) $row['quantity'];
                    $unitPrice = (int) $row['unit_price'];
                    $values = [
                        'stage_id' => $stage['id'],
                        'position' => $i,
                        'name' => $row['name'],
                        'type' => $row['type'],
                        'unit' => $row['unit'] ?? null,
                        'quantity' => $quantity,
                        'unit_price' => $unitPrice,
                        'amount' => (int) round($quantity * $unitPrice),
                    ];
                    $line = ! empty($row['id'])
                        ? tap(EstimateLine::query()->where('project_id', $project->id)->findOrFail($row['id']))->update($values)
                        : $project->estimateLines()->create($values);
                    $keep[] = $line->id;
                }
                EstimateLine::query()->where('project_id', $project->id)
                    ->where('stage_id', $stage['id'])->whereNotIn('id', $keep)->delete();
            }

            $snapshot = $project->stages()->with('lines')->get()->map(fn ($s) => [
                'id' => $s->id,
                'name' => $s->name,
                'plan' => (int) $s->lines->sum('amount'),
                'lines' => $s->lines->map(fn ($l) => $l->only(['id', 'name', 'type', 'unit', 'quantity', 'unit_price', 'amount']))->values(),
            ])->values()->all();

            $version = $project->estimateVersions()->create([
                'number' => (int) $project->estimateVersions()->lockForUpdate()->max('number') + 1,
                'total' => array_sum(array_column($snapshot, 'plan')),
                'note' => $note,
                'snapshot' => $snapshot,
                'created_by' => $author->id,
            ]);
            $project->touch();

            return $version;
        });
    }
}
