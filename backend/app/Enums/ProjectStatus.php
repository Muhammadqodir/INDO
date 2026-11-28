<?php

namespace App\Enums;

/**
 * Where a property development project is, from design to keys in hand.
 */
enum ProjectStatus: string
{
    case Design = 'design';
    case Approval = 'approval';
    case Construction = 'construction';
    case Finishing = 'finishing';
    case Ready = 'ready';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
