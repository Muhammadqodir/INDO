<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\PaymentStatus;
use App\Enums\ProjectStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Projects\SaveProjectRequest;
use App\Http\Resources\PaymentResource;
use App\Http\Resources\ProjectFileResource;
use App\Http\Resources\ProjectResource;
use App\Http\Resources\ProjectUpdateResource;
use App\Models\Project;
use App\Services\ProjectFinance;
use App\Support\Media;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ProjectController extends Controller
{
    /**
     * Projects the user can see, with progress and payment share for the list.
     * Filters: ?status=active|completed|<status>, ?q=name/client/address.
     */
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $projects = Project::query()
            ->visibleTo($user)
            ->with(['stages', 'clients', 'manager'])
            ->withSum('estimateLines as estimate_total', 'amount')
            ->withSum(['payments as paid' => fn (Builder $q) => $q->where('status', PaymentStatus::Paid)], 'paid_amount')
            ->when($request->query('status'), function (Builder $q, string $status) {
                $status === 'active'
                    ? $q->where('status', '!=', ProjectStatus::Completed)
                    : $q->where('status', $status);
            })
            ->when($request->query('q'), function (Builder $q, string $term) {
                $like = '%'.$term.'%';
                $q->where(fn (Builder $w) => $w->where('name', 'like', $like)
                    ->orWhere('address', 'like', $like)
                    ->orWhereHas('clients', fn (Builder $c) => $c->where('name', 'like', $like)));
            })
            ->orderByRaw("case status when 'completed' then 1 else 0 end")
            ->latest('updated_at')
            ->get();

        return response()->json(['data' => $projects->map(fn (Project $p) => [
            ...(new ProjectResource($p))->toArray($request),
            'estimate_total' => (int) $p->estimate_total,
            'paid' => (int) $p->paid,
            'paid_percent' => $p->estimate_total > 0 ? (int) round($p->paid * 100 / $p->estimate_total) : 0,
        ])]);
    }

    /**
     * One project with everything its home screen needs.
     */
    public function show(Request $request, Project $project): JsonResponse
    {
        $user = $request->user();
        $project->load(['stages', 'clients', 'manager']);
        $finance = ProjectFinance::summary($project, $user);

        $latestUpdate = $project->updates()->with(['stage', 'author', 'photos'])->latest()->first();
        $files = $project->files()->visibleTo($user)
            ->with('latestVersion.uploader')->withCount('versions')
            ->latest('updated_at')->limit(6)->get();
        $cameras = $project->cameras()->get();

        return response()->json([
            ...(new ProjectResource($project))->toArray($request),
            'finance' => [...$finance, 'next_payment' => $finance['next_payment'] ? new PaymentResource($finance['next_payment']) : null],
            'latest_update' => $latestUpdate ? new ProjectUpdateResource($latestUpdate) : null,
            'recent_files' => ProjectFileResource::collection($files),
            'cameras' => $cameras->map(fn ($c) => [
                'serial' => $c->serial,
                'name' => $c->name ?? $c->serial,
                'channel' => $c->channel,
                'is_online' => $c->is_online,
                'latest_snapshot_url' => ($s = $c->snapshots()->first()) ? Media::url('snapshot', $s->id) : null,
            ]),
            'counts' => [
                'files' => $project->files()->visibleTo($user)->count(),
                'hidden_files' => $user->isManager() ? $project->files()->where('is_hidden', true)->count() : null,
                'expenses' => $project->expenses()->visibleTo($user)->count(),
                'payments' => $project->payments()->count(),
            ],
        ]);
    }

    public function store(SaveProjectRequest $request): JsonResponse
    {
        $project = DB::transaction(function () use ($request) {
            $project = Project::create([
                'status' => ProjectStatus::Design,
                'manager_id' => $request->user()->id,
                ...$request->safe()->except(['client_ids', 'default_stages']),
            ]);
            if ($request->has('client_ids')) {
                $project->clients()->sync($request->validated('client_ids'));
            }
            if ($request->boolean('default_stages', true)) {
                foreach (Project::DEFAULT_STAGES as $i => $name) {
                    $project->stages()->create(['name' => $name, 'position' => $i]);
                }
            }

            return $project;
        });

        return $this->show($request, $project)->setStatusCode(201);
    }

    public function update(SaveProjectRequest $request, Project $project): JsonResponse
    {
        $project->update($request->safe()->except(['client_ids', 'default_stages']));
        if ($request->has('client_ids')) {
            $project->clients()->sync($request->validated('client_ids'));
        }

        return $this->show($request, $project);
    }

    /** Deletes the project with all its files, finance and stages. */
    public function destroy(Project $project): JsonResponse
    {
        $project->delete();

        return response()->json(['message' => __('messages.projects.deleted')]);
    }
}
