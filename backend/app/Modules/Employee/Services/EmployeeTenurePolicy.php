<?php

declare(strict_types=1);

namespace App\Modules\Employee\Services;

use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Services\Contracts\EmployeeTenurePolicyInterface;
use Carbon\CarbonImmutable;
use DateTimeInterface;

/**
 * The long-service highlight rule (spec §2). Takes "today" as an argument, so it is easy to test.
 */
final class EmployeeTenurePolicy implements EmployeeTenurePolicyInterface
{
    public const HIGHLIGHT_MIN_YEARS = 5;

    public function yearsOfService(Employee $employee, DateTimeInterface $today): int
    {
        $today = $this->startOfDay($today);

        if ($employee->joining_date->greaterThan($today)) {
            return 0;
        }

        return (int) $employee->joining_date->diffInYears($today);
    }

    public function isHighlighted(Employee $employee, DateTimeInterface $today): bool
    {
        return $employee->is_active && $employee->joining_date->lessThan($this->highlightCutoff($today));
    }

    // A cutoff date, not yearsOfService(): "more than 5 years" includes 5 years and 1 day,
    // which whole years would round down to 5.
    public function highlightCutoff(DateTimeInterface $today): CarbonImmutable
    {
        return $this->startOfDay($today)->subYears(self::HIGHLIGHT_MIN_YEARS);
    }

    private function startOfDay(DateTimeInterface $today): CarbonImmutable
    {
        return CarbonImmutable::instance($today)->startOfDay();
    }
}
