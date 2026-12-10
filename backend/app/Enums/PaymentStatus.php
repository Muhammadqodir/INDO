<?php

namespace App\Enums;

enum PaymentStatus: string
{
    case Planned = 'planned';

    case Paid = 'paid';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
