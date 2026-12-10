<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\CameraController;
use App\Http\Controllers\Api\V1\DashboardController;
use App\Http\Controllers\Api\V1\EstimateController;
use App\Http\Controllers\Api\V1\ExpenseController;
use App\Http\Controllers\Api\V1\EzvizSettingsController;
use App\Http\Controllers\Api\V1\FileController;
use App\Http\Controllers\Api\V1\MediaController;
use App\Http\Controllers\Api\V1\NotificationController;
use App\Http\Controllers\Api\V1\PaymentController;
use App\Http\Controllers\Api\V1\ProjectController;
use App\Http\Controllers\Api\V1\ProjectUpdateController;
use App\Http\Controllers\Api\V1\StageController;
use App\Http\Controllers\Api\V1\UserController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->name('api.v1.')->group(function () {
    Route::post('auth/login', [AuthController::class, 'login'])
        ->middleware('throttle:login')
        ->name('auth.login');

    // Stored files behind temporary signed links (App\Support\Media).
    Route::get('media/{kind}/{id}', MediaController::class)
        ->whereNumber('id')
        ->middleware('signed')
        ->name('media');

    Route::middleware(['auth:sanctum', 'active'])->group(function () {
        Route::get('auth/me', [AuthController::class, 'me'])->name('auth.me');
        Route::post('auth/logout', [AuthController::class, 'logout'])->name('auth.logout');
        Route::put('auth/password', [AuthController::class, 'changePassword'])->name('auth.password');

        Route::get('notifications', [NotificationController::class, 'index'])->name('notifications.index');
        Route::post('notifications/read-all', [NotificationController::class, 'readAll'])->name('notifications.read-all');
        Route::post('notifications/{id}/read', [NotificationController::class, 'read'])->name('notifications.read');

        // Reading a project: managers, or clients added to it.
        Route::get('projects', [ProjectController::class, 'index'])->name('projects.index');
        Route::middleware('can:view-project,project')->prefix('projects/{project}')->name('projects.')->group(function () {
            Route::get('/', [ProjectController::class, 'show'])->name('show');
            Route::get('stages', [StageController::class, 'index'])->name('stages.index');
            Route::get('updates', [ProjectUpdateController::class, 'index'])->name('updates.index');
            Route::get('files', [FileController::class, 'index'])->name('files.index');
            Route::get('finance', [EstimateController::class, 'finance'])->name('finance');
            Route::get('estimate', [EstimateController::class, 'show'])->name('estimate.show');
            Route::get('estimate/versions', [EstimateController::class, 'versions'])->name('estimate.versions');
            Route::get('estimate/versions/{number}', [EstimateController::class, 'version'])->whereNumber('number')->name('estimate.version');
            Route::get('payments', [PaymentController::class, 'index'])->name('payments.index');
            Route::get('expenses', [ExpenseController::class, 'index'])->name('expenses.index');
            Route::get('cameras', [CameraController::class, 'forProject'])->name('cameras.index');
        });
        Route::get('files/{file}', [FileController::class, 'show'])->name('files.show');

        // Watching cameras: managers, or clients of the camera's project.
        Route::get('cameras/player-token', [CameraController::class, 'playerToken'])->name('cameras.player-token');
        Route::middleware('can:watch-camera,serial')->group(function () {
            Route::get('cameras/{serial}/live', [CameraController::class, 'live'])->name('cameras.live');
            Route::post('cameras/{serial}/capture', [CameraController::class, 'capture'])->name('cameras.capture');
            Route::get('cameras/{serial}/snapshots', [CameraController::class, 'snapshots'])->name('cameras.snapshots');
        });

        // Everything else is for managers.
        Route::middleware('can:manage')->group(function () {
            Route::get('dashboard', DashboardController::class)->name('dashboard');

            Route::post('projects', [ProjectController::class, 'store'])->name('projects.store');
            Route::put('projects/{project}', [ProjectController::class, 'update'])->name('projects.update');
            Route::delete('projects/{project}', [ProjectController::class, 'destroy'])->name('projects.destroy');

            Route::post('projects/{project}/stages', [StageController::class, 'store'])->name('stages.store');
            Route::put('projects/{project}/stages/order', [StageController::class, 'reorder'])->name('stages.reorder');
            Route::put('stages/{stage}', [StageController::class, 'update'])->name('stages.update');
            Route::delete('stages/{stage}', [StageController::class, 'destroy'])->name('stages.destroy');

            Route::post('projects/{project}/updates', [ProjectUpdateController::class, 'store'])->name('updates.store');
            Route::delete('updates/{update}', [ProjectUpdateController::class, 'destroy'])->name('updates.destroy');

            Route::post('projects/{project}/files', [FileController::class, 'store'])->name('files.store');
            Route::put('files/{file}', [FileController::class, 'update'])->name('files.update');
            Route::delete('files/{file}', [FileController::class, 'destroy'])->name('files.destroy');
            Route::post('files/{file}/versions', [FileController::class, 'storeVersion'])->name('files.versions.store');

            Route::put('projects/{project}/estimate', [EstimateController::class, 'update'])->name('estimate.update');

            Route::post('projects/{project}/payments', [PaymentController::class, 'store'])->name('payments.store');
            Route::put('payments/{payment}', [PaymentController::class, 'update'])->name('payments.update');
            Route::post('payments/{payment}/pay', [PaymentController::class, 'pay'])->name('payments.pay');
            Route::delete('payments/{payment}', [PaymentController::class, 'destroy'])->name('payments.destroy');

            Route::post('projects/{project}/expenses', [ExpenseController::class, 'store'])->name('expenses.store');
            Route::put('expenses/{expense}', [ExpenseController::class, 'update'])->name('expenses.update');
            Route::delete('expenses/{expense}', [ExpenseController::class, 'destroy'])->name('expenses.destroy');

            Route::get('users', [UserController::class, 'index'])->name('users.index');
            Route::post('users', [UserController::class, 'store'])->name('users.store');
            Route::put('users/{user}', [UserController::class, 'update'])->name('users.update');
            Route::delete('users/{user}', [UserController::class, 'destroy'])->name('users.destroy');
            Route::post('users/{user}/password', [UserController::class, 'resetPassword'])->name('users.password');

            // EZVIZ keys and cameras. Keys live on the server; see EzvizClient.
            Route::get('ezviz/settings', [EzvizSettingsController::class, 'show'])->name('ezviz.settings.show');
            Route::put('ezviz/settings', [EzvizSettingsController::class, 'update'])->name('ezviz.settings.update');
            Route::delete('ezviz/settings', [EzvizSettingsController::class, 'destroy'])->name('ezviz.settings.destroy');

            Route::apiResource('cameras', CameraController::class)->parameters(['cameras' => 'serial']);
            Route::post('cameras/{serial}/ptz', [CameraController::class, 'ptz'])->name('cameras.ptz');
            Route::put('cameras/{serial}/encryption', [CameraController::class, 'encryption'])->name('cameras.encryption');
        });
    });
});
