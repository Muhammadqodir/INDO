<?php

namespace App\Enums;

enum ProjectStatus: string
{
    case Design = 'design';

    case Construction = 'construction';

    case Paused = 'paused';

    case Completed = 'completed';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
