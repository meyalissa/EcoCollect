<?php

namespace App\Auth;

use App\Models\User;

interface TokenVerifier
{
    /** Return the user the bearer token belongs to, or null if it is not valid for this verifier. */
    public function resolve(string $token): ?User;
}
