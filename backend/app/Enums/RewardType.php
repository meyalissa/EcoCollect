<?php

namespace App\Enums;

enum RewardType: string
{
    case RecyclingVoucher = 'recycling_voucher';
    case Merchandise = 'merchandise';
    case ShoppingVoucher = 'shopping_voucher';
    case Lifestyle = 'lifestyle';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
