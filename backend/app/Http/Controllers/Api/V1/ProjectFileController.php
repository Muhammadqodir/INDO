<?php

namespace App\Http\Controllers\Api\V1;

use App\Enums\FileCategory;
use App\Http\Controllers\Controller;
use App\Http\Requests\Files\StoreProjectFileRequest;
use App\Http\Requests\Files\UpdateProjectFileRequest;
use App\Http\Resources\ProjectFileResource;
use App\Models\Project;
use App\Models\ProjectFile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\Rule;

class ProjectFileController extends Controller
{
    /**
     * GET /projects/{project}/files?category=
     */
    public function index(Request $request, Project $project): JsonResponse
    {
        Gate::authorize('view', $project);

        $filters = $request->validate([
            'category' => ['nullable', Rule::enum(FileCategory::class)],
        ]);

        $files = $project->files()
            ->when($filters['category'] ?? null, fn ($q, $category) => $q->where('category', $category))
            ->with('latestVersion.uploader')
            ->withCount('versions')
            ->latest('updated_at')
            ->latest('id')
            ->get();

        // Not paginated (a project has tens of files), but shaped like the paginated lists.
        return response()->json(['data' => ProjectFileResource::collection($files)]);
    }

    /**
     * Multipart: file, category, name?, note?  → creates the file with version 1.
     */
    public function store(StoreProjectFileRequest $request, Project $project): JsonResponse
    {
        $upload = $request->file('file');
        $name = $request->validated('name') ?: pathinfo($upload->getClientOriginalName(), PATHINFO_FILENAME);

        $file = DB::transaction(function () use ($request, $project, $upload, $name) {
            $file = $project->files()->create([
                'category' => $request->validated('category'),
                'name' => $name ?: $upload->getClientOriginalName(),
                'created_by' => $request->user()->id,
            ]);
            $file->addVersion($upload, $request->user(), $request->validated('note'));

            return $file;
        });

        $project->touch();

        return $this->detail($file)->response()->setStatusCode(201);
    }

    /**
     * The file with its full version history, newest first.
     */
    public function show(Project $project, ProjectFile $file): ProjectFileResource
    {
        Gate::authorize('view', $project);

        return $this->detail($file);
    }

    public function update(UpdateProjectFileRequest $request, Project $project, ProjectFile $file): ProjectFileResource
    {
        $file->update($request->validated());

        return $this->detail($file);
    }

    public function destroy(Project $project, ProjectFile $file): JsonResponse
    {
        Gate::authorize('manageFiles', $project);

        $file->delete();
        $project->touch();

        return response()->json(['message' => __('messages.files.deleted')]);
    }

    private function detail(ProjectFile $file): ProjectFileResource
    {
        $file->load(['latestVersion.uploader', 'versions.uploader'])->loadCount('versions');

        return new ProjectFileResource($file);
    }
}
