<?php

namespace App\Auth;

/**
 * Single source of truth for whether the Phase 2 development login is usable.
 *
 * Both conditions are required, so a stray ECO_DEV_AUTH=true copied into a
 * production .env still cannot switch it on.
 */
final class DevAuth
{
    public static function enabled(): bool
    {
        return (bool) config('ecocollect.auth.dev_enabled')
            && app()->environment(config('ecocollect.auth.dev_environments', ['local', 'testing']));
    }

    /** True when someone tried to enable it somewhere it is not allowed. */
    public static function misconfigured(): bool
    {
        return (bool) config('ecocollect.auth.dev_enabled') && ! self::enabled();
    }
}
