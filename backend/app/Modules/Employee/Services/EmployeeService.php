<?php

declare(strict_types=1);

namespace App\Modules\Employee\Services;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeDTO;
use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\DTO\EmployeeSummaryDTO;
use App\Modules\Employee\Enums\EmployeeFilter;
use App\Modules\Employee\Enums\EmployeeSort;
use App\Modules\Employee\Exceptions\EmployeeNotFoundException;
use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use App\Modules\Employee\Services\Contracts\EmployeeTenurePolicyInterface;
use Carbon\CarbonImmutable;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * Employee business logic: pages, the summary, add / edit / delete, with service years and the highlight for today.
 */
final class EmployeeService implements EmployeeServiceInterface
{
    public function __construct(
        private readonly EmployeeRepositoryInterface $repository,
        private readonly EmployeeTenurePolicyInterface $tenurePolicy,
    ) {}

    public function paginate(EmployeeListQuery $query): LengthAwarePaginator
    {
        $today = CarbonImmutable::now();

        return $this->repository
            ->paginate($query, $this->tenurePolicy->highlightCutoff($today))
            ->through(fn (Employee $employee) => $this->toDTO($employee, $today));
    }

    public function summary(): EmployeeSummaryDTO
    {
        $cutoff = $this->tenurePolicy->highlightCutoff(CarbonImmutable::now());
        $counts = $this->repository->counts($cutoff);

        return new EmployeeSummaryDTO(
            total: $counts['total'],
            active: $counts['active'],
            longService: $counts['longService'],
            departments: $this->repository->departmentCounts($cutoff),
            longServiceEmployees: $this->firstFive(EmployeeFilter::LongService, EmployeeSort::LongestService),
            recentJoiners: $this->firstFive(EmployeeFilter::All, EmployeeSort::Newest),
        );
    }

    public function getById(int $id): EmployeeDTO
    {
        return $this->toDTO($this->findOrFail($id), CarbonImmutable::now());
    }

    public function create(EmployeeData $data): EmployeeDTO
    {
        return $this->toDTO($this->repository->create($data), CarbonImmutable::now());
    }

    public function update(int $id, EmployeeData $data): EmployeeDTO
    {
        return $this->toDTO($this->repository->update($this->findOrFail($id), $data), CarbonImmutable::now());
    }

    public function delete(int $id): void
    {
        $this->repository->delete($this->findOrFail($id));
    }

    /** @return list<EmployeeDTO> */
    private function firstFive(EmployeeFilter $filter, EmployeeSort $sort): array
    {
        return array_values($this->paginate(new EmployeeListQuery(filter: $filter, sort: $sort, perPage: 5))->items());
    }

    private function findOrFail(int $id): Employee
    {
        return $this->repository->findById($id) ?? throw new EmployeeNotFoundException;
    }

    private function toDTO(Employee $employee, CarbonImmutable $today): EmployeeDTO
    {
        return new EmployeeDTO(
            employee: $employee,
            yearsOfService: $this->tenurePolicy->yearsOfService($employee, $today),
            isHighlighted: $this->tenurePolicy->isHighlighted($employee, $today),
        );
    }
}
