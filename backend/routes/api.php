<?php

use App\Http\Controllers\Api\V1\AuthController;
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
    });
});
