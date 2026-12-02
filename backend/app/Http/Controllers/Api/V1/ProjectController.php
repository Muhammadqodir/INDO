<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\ProjectStatus;
use App\Http\Controllers\Controller;
use App\Http\Requests\Projects\StoreProjectRequest;
use App\Http\Requests\Projects\UpdateProjectRequest;
use App\Http\Resources\ProjectResource;
use App\Models\Project;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;

class ProjectController extends Controller
{
    /**
     * GET /projects?search=&status=&per_page=
     * Admins get every project, foremen only their own.
     */
    public function index(Request $request): AnonymousResourceCollection
    {
        Gate::authorize('viewAny', Project::class);

        $filters = $request->validate([
            'search' => ['nullable', 'string', 'max:100'],
            'status' => ['nullable', Rule::enum(ProjectStatus::class)],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
        ]);

        $projects = Project::query()
            ->visibleTo($request->user())
            ->search($filters['search'] ?? null)
            ->when($filters['status'] ?? null, fn ($q, $status) => $q->where('status', $status))
            ->with('foremen')
            ->withCount('files')
            ->latest('updated_at')
            ->latest('id')
            ->paginate($filters['per_page'] ?? 20)
            ->withQueryString();

        Project::loadCovers($projects->getCollection());

        // How many of the visible (and searched) projects sit at each stage,
        // regardless of the status filter — the app's stage overview.
        $counts = Project::query()
            ->visibleTo($request->user())
            ->search($filters['search'] ?? null)
            ->toBase()
            ->selectRaw('status, count(*) as aggregate')
            ->groupBy('status')
            ->pluck('aggregate', 'status');

        return ProjectResource::collection($projects)->additional(['meta' => [
            'stage_counts' => collect(ProjectStatus::values())
                ->mapWithKeys(fn (string $status) => [$status => (int) ($counts[$status] ?? 0)]),
        ]]);
    }

    public function store(StoreProjectRequest $request): JsonResponse
    {
        $project = DB::transaction(function () use ($request) {
            $project = Project::query()->create([
                ...Arr::except($request->validated(), 'foreman_ids'),
                'created_by' => $request->user()->id,
            ]);
            $project->foremen()->sync($request->validated('foreman_ids', []));

            return $project;
        });

        return $this->resource($project->refresh())->response()->setStatusCode(201);
    }

    public function show(Project $project): ProjectResource
    {
        Gate::authorize('view', $project);

        return $this->resource($project);
    }

    public function update(UpdateProjectRequest $request, Project $project): ProjectResource
    {
        DB::transaction(function () use ($request, $project) {
            $project->update(Arr::except($request->validated(), 'foreman_ids'));

            if ($request->has('foreman_ids')) {
                $project->foremen()->sync($request->validated('foreman_ids'));
                $project->touch();
            }
        });

        return $this->resource($project);
    }

    public function destroy(Project $project): JsonResponse
    {
        Gate::authorize('delete', $project);

        $project->delete();

        return response()->json(['message' => __('messages.projects.deleted')]);
    }

    private function resource(Project $project): ProjectResource
    {
        $project->load('foremen')->loadCount('files');
        Project::loadCovers(collect([$project]));

        return new ProjectResource($project);
    }
}
