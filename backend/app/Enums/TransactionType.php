<?php

namespace App\Enums;

enum TransactionType: string
{
    case Earned = 'earned';
    case Redeemed = 'redeemed';
    case Adjustment = 'adjustment';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
