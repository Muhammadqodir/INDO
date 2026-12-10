<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Projects\ReorderStagesRequest;
use App\Http\Requests\Projects\SaveStageRequest;
use App\Http\Resources\StageResource;
use App\Models\Project;
use App\Models\Stage;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;
use Illuminate\Support\Facades\DB;

class StageController extends Controller
{
    public function index(Project $project): AnonymousResourceCollection
    {
        return StageResource::collection($project->stages)->additional(['progress' => $project->progress()]);
    }

    public function store(SaveStageRequest $request, Project $project): StageResource
    {
        $stage = $project->stages()->create([
            ...$request->validated(),
            'position' => (int) $project->stages()->max('position') + 1,
        ]);

        return new StageResource($stage);
    }

    /** Edits a stage. Progress changes meant for the client go through updates (news). */
    public function update(SaveStageRequest $request, Stage $stage): StageResource
    {
        $stage->update($request->validated());

        return new StageResource($stage);
    }

    public function destroy(Stage $stage): JsonResponse
    {
        $stage->delete();

        return response()->json(['message' => __('messages.stages.deleted')]);
    }

    public function reorder(ReorderStagesRequest $request, Project $project): AnonymousResourceCollection
    {
        $ids = $request->validated('ids');
        abort_unless($project->stages()->whereKey($ids)->count() === count($ids), 422);
        DB::transaction(function () use ($ids) {
            foreach ($ids as $i => $id) {
                Stage::query()->whereKey($id)->update(['position' => $i]);
            }
        });

        return $this->index($project->refresh());
    }
}
