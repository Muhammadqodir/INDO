<?php

namespace App\Enums;

/**
 * Kinds of project documents: renders, structural drawings,
 * engineering schemas (electrical, plumbing, HVAC) and anything else.
 */
enum FileCategory: string
{
    case Render = 'render';
    case Structure = 'structure';
    case Schema = 'schema';
    case Other = 'other';
}
