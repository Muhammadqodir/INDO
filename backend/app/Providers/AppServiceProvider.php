<?php

namespace App\Providers;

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

        // EZVIZ site cameras: admins only until owners get access per project.
        Route::pattern('serial', '[A-Za-z0-9]+');
        Gate::define('cameras', fn (User $user) => $user->isAdmin());

        RateLimiter::for('login', function (Request $request) {
            $login = mb_strtolower((string) $request->input('login'));

            return [
                Limit::perMinute(5)->by($login.'|'.$request->ip()),
                Limit::perMinute(30)->by($request->ip()),
            ];
        });
    }
}
