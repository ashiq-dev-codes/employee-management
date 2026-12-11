<?php

declare(strict_types=1);

namespace App\Modules\Employee\DTO;

/**
 * The whole team at a glance, for the Dashboard and the filter chips. Read by EmployeeSummaryResource.
 */
final readonly class EmployeeSummaryDTO
{
    /**
     * @param  list<array{name: string, total: int, longService: int}>  $departments  By head count, then name.
     * @param  list<EmployeeDTO>  $longServiceEmployees  Longest service first.
     * @param  list<EmployeeDTO>  $recentJoiners  Latest joining date first.
     */
    public function __construct(
        public int $total,
        public int $active,
        public int $longService,
        public array $departments,
        public array $longServiceEmployees,
        public array $recentJoiners,
    ) {}

    public function inactive(): int
    {
        return $this->total - $this->active;
    }
}
