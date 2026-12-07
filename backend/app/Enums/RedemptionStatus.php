<?php

namespace App\Enums;

enum RedemptionStatus: string
{
    case Issued = 'issued';
    case Used = 'used';
    case Cancelled = 'cancelled';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
