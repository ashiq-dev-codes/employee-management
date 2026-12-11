<?php

declare(strict_types=1);

namespace App\Modules\Employee\Services\Contracts;

use App\Modules\Employee\Models\Employee;
use Carbon\CarbonImmutable;
use DateTimeInterface;

interface EmployeeTenurePolicyInterface
{
    /** Whole completed years of service on $today; 0 for a joining date in the future. */
    public function yearsOfService(Employee $employee, DateTimeInterface $today): int;

    /** Active and more than 5 years of service on $today (spec §2). */
    public function isHighlighted(Employee $employee, DateTimeInterface $today): bool;

    /** Active employees who joined before this date are highlighted on $today: lets a query filter by the rule. */
    public function highlightCutoff(DateTimeInterface $today): CarbonImmutable;
}
