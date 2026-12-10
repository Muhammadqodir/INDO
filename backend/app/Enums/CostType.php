<?php

namespace App\Enums;

enum CostType: string
{
    case Material = 'material';

    case Labor = 'labor';

    case Equipment = 'equipment';

    case Transport = 'transport';

    case Other = 'other';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
