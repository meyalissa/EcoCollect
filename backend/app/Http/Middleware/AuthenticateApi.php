<?php

namespace App\Http\Middleware;

use App\Auth\DevAuth;
use App\Auth\DevTokenVerifier;
use App\Auth\FirebaseTokenVerifier;
use App\Enums\UserStatus;
use Closure;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

/**
 * Resolves the Bearer token into Auth::user().
 *
 * Usage: `api.auth` (token required) or `api.auth:optional` (public route
 * that behaves differently for signed-in admins).
 */
class AuthenticateApi
{
    public function __construct(
        private readonly DevTokenVerifier $dev,
        private readonly FirebaseTokenVerifier $firebase,
    ) {}

    public function handle(Request $request, Closure $next, string $mode = 'required'): Response
    {
        // Never carry a user over from a previous request (long-running workers, tests).
        Auth::forgetUser();

        $token = $request->bearerToken();
        $user = $token ? $this->resolve($token) : null;

        if ($user === null) {
            if ($mode === 'optional' && $token === null) {
                return $next($request);
            }
            throw new AuthenticationException($token ? 'Invalid or expired token.' : 'Unauthenticated.');
        }

        if ($user->status !== UserStatus::Active) {
            throw new AccessDeniedHttpException('This account is suspended.');
        }

        Auth::setUser($user);

        return $next($request);
    }

    private function resolve(string $token)
    {
        if (config('ecocollect.auth.driver') === 'firebase') {
            if ($user = $this->firebase->resolve($token)) {
                return $user;
            }
        }

        return DevAuth::enabled() ? $this->dev->resolve($token) : null;
    }
}
