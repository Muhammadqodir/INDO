<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Projects\SyncForemenRequest;
use App\Http\Resources\ProjectResource;
use App\Models\Project;

class ProjectForemanController extends Controller
{
    /**
     * PUT /projects/{project}/foremen  { foreman_ids: [..] }
     * Replaces the set of foremen (prorabs) assigned to the project.
     */
    public function update(SyncForemenRequest $request, Project $project): ProjectResource
    {
        $project->foremen()->sync($request->validated('foreman_ids'));
        $project->touch();

        $project->load('foremen')->loadCount('files');
        Project::loadCovers(collect([$project]));

        return new ProjectResource($project);
    }
}
