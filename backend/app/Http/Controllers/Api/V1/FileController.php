<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Files\StoreFileRequest;
use App\Http\Requests\Files\StoreVersionRequest;
use App\Http\Requests\Files\UpdateFileRequest;
use App\Http\Resources\ProjectFileResource;
use App\Models\Project;
use App\Models\ProjectFile;
use App\Services\Notifier;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;

/** Project files (renders, plans, sizes, documents), each with numbered versions. */
class FileController extends Controller
{
    public function index(Request $request, Project $project): JsonResponse
    {
        $files = $project->files()
            ->visibleTo($request->user())
            ->with('latestVersion.uploader')->withCount('versions')
            ->when($request->query('category'), fn ($q, $c) => $q->where('category', $c))
            ->when($request->query('q'), fn ($q, $t) => $q->where('title', 'like', '%'.$t.'%'))
            ->orderBy('category')->latest('updated_at')
            ->get();

        return response()->json(['data' => ProjectFileResource::collection($files)]);
    }

    public function show(Request $request, ProjectFile $file): ProjectFileResource
    {
        $user = $request->user();
        abort_unless($user->canSeeProject($file->project_id) && ($user->isManager() || ! $file->is_hidden), 404);

        return new ProjectFileResource($file->load(['latestVersion.uploader', 'versions.uploader'])->loadCount('versions'));
    }

    public function store(StoreFileRequest $request, Project $project): ProjectFileResource
    {
        $file = DB::transaction(function () use ($request, $project) {
            $file = $project->files()->create([
                ...$request->safe()->only(['title', 'category', 'is_hidden']),
                'created_by' => $request->user()->id,
            ]);
            $this->addVersion($file, $request->file('file'), $request->validated('note'), $request->user()->id);

            return $file;
        });
        $this->notify($request, $file, 1);

        return new ProjectFileResource($file->load(['latestVersion.uploader', 'versions.uploader'])->loadCount('versions'));
    }

    public function update(UpdateFileRequest $request, ProjectFile $file): ProjectFileResource
    {
        $file->update($request->validated());

        return new ProjectFileResource($file->load(['latestVersion.uploader', 'versions.uploader'])->loadCount('versions'));
    }

    /** Adds the next version; older versions stay in the history. */
    public function storeVersion(StoreVersionRequest $request, ProjectFile $file): ProjectFileResource
    {
        $version = DB::transaction(fn () => $this->addVersion($file, $request->file('file'), $request->validated('note'), $request->user()->id));
        $file->touch();
        $this->notify($request, $file, $version);

        return new ProjectFileResource($file->load(['latestVersion.uploader', 'versions.uploader'])->loadCount('versions'));
    }

    public function destroy(ProjectFile $file): JsonResponse
    {
        $file->delete();

        return response()->json(['message' => __('messages.files.deleted')]);
    }

    private function addVersion(ProjectFile $file, UploadedFile $upload, ?string $note, int $userId): int
    {
        $number = (int) $file->versions()->lockForUpdate()->max('number') + 1;
        $file->versions()->create([
            'number' => $number,
            'path' => $upload->store($file->project->storageDir().'/files/'.$file->id),
            'original_name' => mb_substr($upload->getClientOriginalName(), 0, 255),
            'mime' => $upload->getMimeType(),
            'size' => $upload->getSize(),
            'note' => $note,
            'uploaded_by' => $userId,
        ]);

        return $number;
    }

    private function notify(Request $request, ProjectFile $file, int $number): void
    {
        if ($file->is_hidden || ! $request->boolean('notify', true)) {
            return;
        }
        Notifier::clients($file->project, 'file_version', [
            'title' => $file->title,
            'version' => 'v'.$number,
            'note' => (string) $request->input('note'),
        ], ['screen' => 'file', 'id' => $file->id]);
    }
}
