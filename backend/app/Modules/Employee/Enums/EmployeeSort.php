<?php

declare(strict_types=1);

namespace App\Modules\Employee\Enums;

/**
 * The order a list comes in (the `sort` query of spec §4); ties are broken by name.
 */
enum EmployeeSort: string
{
    case Name = 'name';
    case LongestService = 'longest_service';
    case Newest = 'newest';
}
