<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;

/**
 * Images are referenced, never stored in MySQL. Accepts http(s) URLs today and
 * s3:// object keys for Phase 3 (AWS S3).
 */
class ImageReference implements ValidationRule
{
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (! is_string($value) || strlen($value) > 2048 || ! preg_match('#^(https?://[^\s]+|s3://[a-z0-9.\-]+/[^\s]+)$#i', $value)) {
            $fail('The :attribute must be an http(s) URL or s3:// object reference (max 2048 characters).');
        }
    }
}
