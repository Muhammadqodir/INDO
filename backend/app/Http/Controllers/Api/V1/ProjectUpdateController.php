<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Projects\StoreUpdateRequest;
use App\Http\Resources\ProjectUpdateResource;
use App\Models\Project;
use App\Models\ProjectUpdate;
use App\Models\Stage;
use App\Services\Notifier;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/** The project's news feed: manager posts with photos and progress changes. */
class ProjectUpdateController extends Controller
{
    public function index(Request $request, Project $project): AnonymousResourceCollection
    {
        $updates = $project->updates()
            ->with(['stage', 'author', 'photos'])
            ->when($request->query('stage_id'), fn ($q, $id) => $q->where('stage_id', $id))
            ->latest()->latest('id')
            ->paginate(20);

        return ProjectUpdateResource::collection($updates);
    }

    public function store(StoreUpdateRequest $request, Project $project): ProjectUpdateResource
    {
        $update = DB::transaction(function () use ($request, $project) {
            $stage = $request->filled('stage_id') ? Stage::find($request->validated('stage_id')) : null;
            $progress = $request->validated('progress');
            $from = $stage?->progress;
            if ($stage && $progress !== null) {
                $stage->update(['progress' => $progress]);
            }

            $update = $project->updates()->create([
                'stage_id' => $stage?->id,
                'body' => $request->validated('body'),
                'progress_from' => $progress !== null ? $from : null,
                'progress_to' => $progress,
                'author_id' => $request->user()->id,
            ]);
            foreach ($request->file('photos', []) as $photo) {
                $update->photos()->create(['path' => $photo->store($project->storageDir().'/updates')]);
            }
            $project->touch();

            return $update;
        });

        if ($request->boolean('notify', true)) {
            $stageName = $update->stage?->name;
            if ($update->body || $update->photos()->exists()) {
                Notifier::clients($project, 'update_posted', [
                    'stage' => $stageName ?? $project->name,
                    'text' => Str::limit((string) $update->body, 120),
                ], ['screen' => 'stages']);
            } else {
                Notifier::clients($project, 'stage_progress', [
                    'stage' => $stageName, 'from' => $update->progress_from, 'to' => $update->progress_to,
                ], ['screen' => 'stages']);
            }
        }

        return new ProjectUpdateResource($update->load(['stage', 'author', 'photos']));
    }

    public function destroy(ProjectUpdate $update): JsonResponse
    {
        $update->delete();

        return response()->json(['message' => __('messages.updates.deleted')]);
    }
}
