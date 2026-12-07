<?php

return [

    /*
    |--------------------------------------------------------------------------
    | API authentication
    |--------------------------------------------------------------------------
    |
    | "dev"      – Phase 2 local testing tokens issued by POST /api/dev/login.
    | "firebase" – Phase 3: verify Firebase ID tokens, map to users.firebase_uid.
    |
    | Dev auth is double-gated: ECO_DEV_AUTH must be true AND APP_ENV must be
    | "local" or "testing". In any other environment the dev routes are never
    | registered and dev tokens are rejected, even if ECO_DEV_AUTH=true.
    |
    */

    'auth' => [
        'driver' => env('ECO_AUTH_DRIVER', 'dev'),
        'dev_enabled' => (bool) env('ECO_DEV_AUTH', false),
        'dev_environments' => ['local', 'testing'],
        'dev_token_ttl_hours' => (int) env('ECO_DEV_TOKEN_TTL_HOURS', 24),
    ],

    'firebase' => [
        // Phase 3 only. Never put service-account secrets in this file.
        'project_id' => env('FIREBASE_PROJECT_ID'),
    ],

    /*
    |--------------------------------------------------------------------------
    | Business rules
    |--------------------------------------------------------------------------
    */

    // Minimum total estimated weight for a doorstep pickup (matches the app).
    'min_pickup_kg' => (float) env('ECO_MIN_PICKUP_KG', 2),

    // Upper bound for a single verified weight, as a sanity check.
    'max_pickup_kg' => (float) env('ECO_MAX_PICKUP_KG', 500),

];
