<?php

namespace App\Enums;

enum ImageType: string
{
    case RecyclableMaterial = 'recyclable_material';
    case CollectionVerification = 'collection_verification';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
