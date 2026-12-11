<?php

declare(strict_types=1);

namespace App\Modules\Employee\DTO;

use App\Modules\Employee\Enums\EmployeeFilter;
use App\Modules\Employee\Enums\EmployeeSort;

/**
 * The validated list query: which employees, in what order, which page.
 */
final readonly class EmployeeListQuery
{
    public const DEFAULT_PER_PAGE = 20;

    public const MAX_PER_PAGE = 100;

    public function __construct(
        public ?string $search = null,
        public EmployeeFilter $filter = EmployeeFilter::All,
        public EmployeeSort $sort = EmployeeSort::Name,
        public int $page = 1,
        public int $perPage = self::DEFAULT_PER_PAGE,
    ) {}
}
