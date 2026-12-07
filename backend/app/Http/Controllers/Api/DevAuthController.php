<?php

namespace App\Http\Controllers\Api;

use App\Auth\DevTokenVerifier;
use App\Enums\UserStatus;
use App\Http\Controllers\Controller;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

/**
 * LOCAL DEVELOPMENT LOGIN — identifies a user by e-mail only, no password.
 * The route is only registered when DevAuth::enabled() (local/testing + ECO_DEV_AUTH=true).
 * Replaced by Firebase Authentication in Phase 3.
 */
class DevAuthController extends Controller
{
    public function login(Request $request, DevTokenVerifier $tokens): JsonResponse
    {
        $data = $request->validate(['email' => ['required', 'email']]);

        $user = User::where('email', $data['email'])->first();
        if ($user === null) {
            return response()->json(['success' => false, 'message' => 'No user with that e-mail.', 'data' => null], 404);
        }
        if ($user->status !== UserStatus::Active) {
            throw new AccessDeniedHttpException('This account is suspended.');
        }

        $issued = $tokens->issue($user);

        return $this->ok([
            'token' => $issued['token'],
            'token_type' => 'Bearer',
            'expires_at' => $issued['expires_at'],
            'user' => (new UserResource($user))->resolve($request),
            'warning' => 'Development token. Not available outside the local environment.',
        ], 'Development login successful.');
    }
}
