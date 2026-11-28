<?php

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\RateLimiter;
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

        RateLimiter::for('login', function (Request $request) {
            $login = mb_strtolower((string) $request->input('login'));

            return [
                Limit::perMinute(5)->by($login.'|'.$request->ip()),
                Limit::perMinute(30)->by($request->ip()),
            ];
        });
    }
}
