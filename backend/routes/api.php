<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CameraController;
use App\Http\Controllers\Api\V1\EzvizSettingsController;
use App\Http\Controllers\Api\V1\ProjectController;
use App\Http\Controllers\Api\V1\ProjectFileController;
use App\Http\Controllers\Api\V1\ProjectFileVersionController;
use App\Http\Controllers\Api\V1\ProjectForemanController;
use App\Http\Controllers\Api\V1\UserController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->name('api.v1.')->group(function () {
    Route::post('auth/login', [AuthController::class, 'login'])
        ->middleware('throttle:login')
        ->name('auth.login');

    // Signed, expiring links: work in <img> tags and browser tabs without a token.
    Route::get('downloads/{version}', [ProjectFileVersionController::class, 'download'])
        ->middleware('signed')
        ->name('downloads.show');

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        Route::get('auth/me', [AuthController::class, 'me'])->name('auth.me');
        Route::post('auth/logout', [AuthController::class, 'logout'])->name('auth.logout');

        Route::apiResource('users', UserController::class);

        Route::apiResource('projects', ProjectController::class);
        Route::put('projects/{project}/foremen', [ProjectForemanController::class, 'update'])
            ->name('projects.foremen.update');

        Route::scopeBindings()->group(function () {
            Route::apiResource('projects.files', ProjectFileController::class);
            Route::post('projects/{project}/files/{file}/versions', [ProjectFileVersionController::class, 'store'])
                ->name('projects.files.versions.store');
        });

        // EZVIZ site cameras (admins). Keys live on the server; see EzvizClient.
        Route::middleware('can:cameras')->group(function () {
            Route::get('ezviz/settings', [EzvizSettingsController::class, 'show'])->name('ezviz.settings.show');
            Route::put('ezviz/settings', [EzvizSettingsController::class, 'update'])->name('ezviz.settings.update');
            Route::delete('ezviz/settings', [EzvizSettingsController::class, 'destroy'])->name('ezviz.settings.destroy');

            Route::get('cameras/player-token', [CameraController::class, 'playerToken'])->name('cameras.player-token');
            Route::apiResource('cameras', CameraController::class)->parameters(['cameras' => 'serial']);
            Route::get('cameras/{serial}/live', [CameraController::class, 'live'])->name('cameras.live');
            Route::post('cameras/{serial}/capture', [CameraController::class, 'capture'])->name('cameras.capture');
            Route::post('cameras/{serial}/ptz', [CameraController::class, 'ptz'])->name('cameras.ptz');
            Route::put('cameras/{serial}/encryption', [CameraController::class, 'encryption'])->name('cameras.encryption');
        });
    });
});
