<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Finance\SaveEstimateRequest;
use App\Http\Resources\PaymentResource;
use App\Models\EstimateVersion;
use App\Models\Expense;
use App\Models\Project;
use App\Services\EstimateService;
use App\Services\ProjectFinance;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/** The smeta (estimate): stages → lines, plan vs. spent, and its versions. */
class EstimateController extends Controller
{
    /** Totals for the finance header. */
    public function finance(Request $request, Project $project): JsonResponse
    {
        $summary = ProjectFinance::summary($project, $request->user());

        return response()->json([...$summary, 'next_payment' => $summary['next_payment'] ? new PaymentResource($summary['next_payment']) : null]);
    }

    public function show(Request $request, Project $project): JsonResponse
    {
        $user = $request->user();
        $spentByLine = Expense::query()->where('project_id', $project->id)->visibleTo($user)
            ->whereNotNull('estimate_line_id')->groupBy('estimate_line_id')
            ->selectRaw('estimate_line_id, sum(amount) as total')->pluck('total', 'estimate_line_id');
        $spentByStage = Expense::query()->where('project_id', $project->id)->visibleTo($user)
            ->whereNotNull('stage_id')->groupBy('stage_id')
            ->selectRaw('stage_id, sum(amount) as total')->pluck('total', 'stage_id');

        $stages = $project->stages()->with('lines')->get()->map(fn ($stage) => [
            'id' => $stage->id,
            'name' => $stage->name,
            'progress' => $stage->progress,
            'plan' => (int) $stage->lines->sum('amount'),
            'spent' => (int) ($spentByStage[$stage->id] ?? 0),
            'lines' => $stage->lines->map(fn ($line) => [
                'id' => $line->id,
                'name' => $line->name,
                'type' => $line->type->value,
                'unit' => $line->unit,
                'quantity' => $line->quantity,
                'unit_price' => $line->unit_price,
                'amount' => $line->amount,
                'spent' => (int) ($spentByLine[$line->id] ?? 0),
            ])->values(),
        ]);
        $version = $project->estimateVersions()->latest('number')->first();

        return response()->json([
            'version' => $version?->number ?? 0,
            'version_note' => $version?->note,
            'saved_at' => $version?->created_at?->toIso8601String(),
            'total' => (int) $stages->sum('plan'),
            'spent' => (int) $spentByStage->sum() + (int) Expense::query()->where('project_id', $project->id)->visibleTo($user)->whereNull('stage_id')->sum('amount'),
            'stages' => $stages,
        ]);
    }

    /** Saves the whole smeta as the next version (the client sees it right away). */
    public function update(SaveEstimateRequest $request, Project $project, EstimateService $estimates): JsonResponse
    {
        $estimates->save($project, $request->validated('stages'), $request->validated('note'), $request->user());

        return $this->show($request, $project);
    }

    public function versions(Project $project): JsonResponse
    {
        return response()->json(['data' => $project->estimateVersions()->with('author')->latest('number')->get()
            ->map(fn (EstimateVersion $v) => [
                'number' => $v->number,
                'total' => $v->total,
                'note' => $v->note,
                'author' => $v->author?->name,
                'created_at' => $v->created_at?->toIso8601String(),
            ])]);
    }

    public function version(Project $project, int $number): JsonResponse
    {
        $version = $project->estimateVersions()->where('number', $number)->firstOrFail();

        return response()->json([
            'number' => $version->number,
            'total' => $version->total,
            'note' => $version->note,
            'created_at' => $version->created_at?->toIso8601String(),
            'stages' => $version->snapshot,
        ]);
    }
}
