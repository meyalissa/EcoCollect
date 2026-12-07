<?php

namespace App\Auth;

use App\Models\User;

/**
 * LOCAL DEVELOPMENT ONLY.
 *
 * Token format: dev.<userId>.<expiresAtUnix>.<hmac-sha256>
 * Signed with APP_KEY so it cannot be forged by editing the user id, but it is
 * NOT a real login: whoever can reach /api/dev/login can act as any user.
 * That is exactly why it is disabled outside local/testing (see DevAuth).
 */
final class DevTokenVerifier implements TokenVerifier
{
    private const PREFIX = 'dev';

    public function issue(User $user): array
    {
        $expires = now()->addHours(config('ecocollect.auth.dev_token_ttl_hours', 24));
        $payload = self::PREFIX.'.'.$user->id.'.'.$expires->getTimestamp();

        return [
            'token' => $payload.'.'.$this->sign($payload),
            'expires_at' => $expires->toIso8601String(),
        ];
    }

    public function resolve(string $token): ?User
    {
        if (! DevAuth::enabled()) {
            return null;
        }

        $parts = explode('.', $token);
        if (count($parts) !== 4 || $parts[0] !== self::PREFIX || ! ctype_digit($parts[1]) || ! ctype_digit($parts[2])) {
            return null;
        }

        [$prefix, $userId, $expires, $signature] = $parts;
        if (! hash_equals($this->sign("$prefix.$userId.$expires"), $signature)) {
            return null;
        }
        if ((int) $expires < now()->getTimestamp()) {
            return null;
        }

        return User::find((int) $userId);
    }

    private function sign(string $payload): string
    {
        return hash_hmac('sha256', $payload, (string) config('app.key'));
    }
}
