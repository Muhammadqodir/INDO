<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Files\StoreFileVersionRequest;
use App\Http\Resources\ProjectFileResource;
use App\Models\Project;
use App\Models\ProjectFile;
use App\Models\ProjectFileVersion;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ProjectFileVersionController extends Controller
{
    /**
     * Multipart: file, note?  → uploads the next version of a file.
     */
    public function store(StoreFileVersionRequest $request, Project $project, ProjectFile $file): JsonResponse
    {
        $file->addVersion($request->file('file'), $request->user(), $request->validated('note'));
        $project->touch();

        $file->load(['latestVersion.uploader', 'versions.uploader'])->loadCount('versions');

        return (new ProjectFileResource($file))->response()->setStatusCode(201);
    }

    /**
     * GET /downloads/{version}?signature=…  (signed link, no bearer token).
     * Images and PDFs open inline unless ?download=1.
     */
    public function download(Request $request, ProjectFileVersion $version): StreamedResponse
    {
        $disk = Storage::disk('local');
        abort_unless($disk->exists($version->path), 404);

        $inline = ! $request->boolean('download') && $version->canDisplayInline();

        return $disk->response(
            $version->path,
            $version->original_name,
            [
                'Content-Type' => $version->mime ?: 'application/octet-stream',
                'Cache-Control' => 'private, max-age=3600',
                'X-Content-Type-Options' => 'nosniff',
                'Content-Security-Policy' => "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'; sandbox",
            ],
            $inline ? 'inline' : 'attachment',
        );
    }
}
