<?php

namespace App\Auth;

use App\Models\User;

/**
 * PHASE 3 PLACEHOLDER — intentionally rejects every token today.
 *
 * Phase 3 implementation outline:
 *   1. composer require kreait/laravel-firebase (or verify the JWT against
 *      Google's public keys with firebase/php-jwt).
 *   2. Verify the ID token: signature, aud == FIREBASE_PROJECT_ID,
 *      iss == https://securetoken.google.com/<project>, exp/iat.
 *   3. Look up User::where('firebase_uid', $claims['sub']); on first sign-in
 *      link by verified e-mail or create a member account.
 *   4. Set ECO_AUTH_DRIVER=firebase and ECO_DEV_AUTH=false.
 *
 * No controller, policy or service needs to change: they only see Auth::user().
 */
final class FirebaseTokenVerifier implements TokenVerifier
{
    public function resolve(string $token): ?User
    {
        return null;
    }
}
