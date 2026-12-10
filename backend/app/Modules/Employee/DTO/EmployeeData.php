<?php

declare(strict_types=1);

namespace App\Modules\Employee\DTO;

use Carbon\CarbonImmutable;

/**
 * The validated input of an add or edit: what the repository writes to `users` and `employees`.
 */
final readonly class EmployeeData
{
    public function __construct(
        public string $name,
        public string $email,
        public string $designation,
        public string $department,
        public CarbonImmutable $joiningDate,
        public bool $isActive,
    ) {}
}
