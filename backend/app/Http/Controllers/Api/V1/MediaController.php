<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\CameraSnapshot;
use App\Models\Expense;
use App\Models\FileVersion;
use App\Models\Payment;
use App\Models\UpdatePhoto;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

/**
 * Serves a stored file behind a temporary signed URL (see App\Support\Media).
 * The signature is the authorization: links are only handed to users who
 * may see the item.
 */
class MediaController extends Controller
{
    public function __invoke(Request $request, string $kind, int $id): StreamedResponse
    {
        [$path, $name] = match ($kind) {
            'version' => (fn ($v) => [$v->path, $v->original_name])(FileVersion::findOrFail($id)),
            'expense' => [Expense::findOrFail($id)->receipt_path, null],
            'payment' => [Payment::findOrFail($id)->receipt_path, null],
            'photo' => [UpdatePhoto::findOrFail($id)->path, null],
            'snapshot' => [CameraSnapshot::findOrFail($id)->path, null],
            default => abort(404),
        };
        abort_unless($path && Storage::exists($path), 404);

        $headers = ['Cache-Control' => 'private, max-age=21600'];

        return $request->boolean('dl')
            ? Storage::download($path, $name ?? basename($path), $headers)
            : Storage::response($path, $name ?? basename($path), $headers);
    }
}
