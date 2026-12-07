<?php

namespace App\Providers;

use App\Auth\DevAuth;
use App\Auth\DevTokenVerifier;
use App\Auth\FirebaseTokenVerifier;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->singleton(DevTokenVerifier::class);
        $this->app->singleton(FirebaseTokenVerifier::class);
    }

    public function boot(): void
    {
        // Surface lazy-loading and silently-discarded attributes during development.
        Model::preventLazyLoading(! $this->app->isProduction());

        // Dev auth was switched on outside local/testing: it stays OFF (fail
        // closed) and we shout about it in the log.
        if (DevAuth::misconfigured()) {
            Log::critical('ECO_DEV_AUTH=true is ignored because APP_ENV='.$this->app->environment().'. Remove it from .env.');
        }
    }
}
