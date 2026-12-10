<?php

namespace App\Enums;

enum PaymentMethod: string
{
    case Bank = 'bank';

    case Cash = 'cash';

    case Card = 'card';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
