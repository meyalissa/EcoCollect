<?php

namespace App\Http\Middleware;

use App\Enums\UserRole;
use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

/** Usage: `role:admin` or `role:admin,operator`. Must run after api.auth. */
class EnsureRole
{
    public function handle(Request $request, Closure $next, string ...$roles): Response
    {
        $user = $request->user();
        if ($user === null) {
            throw new AuthenticationException;
        }

        $allowed = array_map(fn (string $r) => UserRole::from($r), $roles);
        if (! in_array($user->role, $allowed, true)) {
            throw new AccessDeniedHttpException('This action requires the '.implode(' or ', $roles).' role.');
        }

        return $next($request);
    }
}
