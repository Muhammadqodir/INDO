<?php

namespace App\Providers;

use App\Models\Camera;
use App\Models\Project;
use App\Models\User;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        Model::shouldBeStrict(! $this->app->isProduction());
        JsonResource::withoutWrapping();

        Route::pattern('serial', '[A-Za-z0-9]+');

        // Managers run everything; clients only see their own projects.
        Gate::define('manage', fn (User $user) => $user->isManager());
        Gate::define('view-project', fn (User $user, Project $project) => $user->canSeeProject($project));
        // EZVIZ keys and camera management.
        Gate::define('cameras', fn (User $user) => $user->isManager());
        // Live video, captures and snapshots: managers, or clients of the camera's project.
        Gate::define('watch-camera', fn (User $user, string $serial) => $user->isManager()
            || Camera::query()->where('serial', strtoupper($serial))
                ->whereHas('project.clients', fn ($q) => $q->whereKey($user->id))->exists());

        RateLimiter::for('login', function (Request $request) {
            $login = mb_strtolower((string) $request->input('login'));

            return [
                Limit::perMinute(5)->by($login.'|'.$request->ip()),
                Limit::perMinute(30)->by($request->ip()),
            ];
        });
    }
}
