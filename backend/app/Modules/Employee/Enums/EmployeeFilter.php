<?php

declare(strict_types=1);

namespace App\Modules\Employee\Enums;

/**
 * Which employees a list shows (the `filter` query of spec §4).
 */
enum EmployeeFilter: string
{
    case All = 'all';
    case LongService = 'long_service';
    case Active = 'active';
    case Inactive = 'inactive';
}
