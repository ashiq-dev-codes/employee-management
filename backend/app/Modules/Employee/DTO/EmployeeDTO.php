<?php

declare(strict_types=1);

namespace App\Modules\Employee\DTO;

use App\Modules\Employee\Models\Employee;

/**
 * An employee plus the values the service worked out for today. Read by EmployeeResource.
 */
final readonly class EmployeeDTO
{
    public function __construct(
        public Employee $employee,
        public int $yearsOfService,
        public bool $isHighlighted,
    ) {}
}
