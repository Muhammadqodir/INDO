<?php

namespace App\Enums;

enum FileCategory: string
{
    case Render = 'render';

    case Plan = 'plan';

    case Size = 'size';

    case Doc = 'doc';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }
}
