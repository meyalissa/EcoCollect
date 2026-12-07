<?php

namespace App\Exceptions;

use RuntimeException;

/**
 * A request that is well-formed but not allowed in the current state,
 * e.g. assigning a cancelled pickup (409) or redeeming without enough points (422).
 */
class BusinessRuleException extends RuntimeException
{
    public function __construct(string $message, public readonly int $status = 409)
    {
        parent::__construct($message);
    }
}
