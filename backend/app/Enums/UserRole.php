<?php

namespace App\Enums;

enum UserRole: string
{
    /** Runs everything: projects, people, finance, cameras, EZVIZ keys. */
    case Manager = 'manager';

    /** Sees only the projects they are added to; hidden items are filtered out. */
    case Client = 'client';

    /** @return list<string> */
    public static function values(): array
    {
        return array_column(self::cases(), 'value');
    }

    public function label(): string
    {
        return __('roles.'.$this->value);
    }
}
