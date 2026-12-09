<?php

declare(strict_types=1);

namespace App\Modules\Employee\Services;

use App\Modules\Employee\DTO\EmployeeDTO;
use App\Modules\Employee\Exceptions\EmployeeNotFoundException;
use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use App\Modules\Employee\Services\Contracts\EmployeeTenurePolicyInterface;
use Carbon\CarbonImmutable;

/**
 * Employee business logic: loads employees and adds service years and the highlight for today.
 */
final class EmployeeService implements EmployeeServiceInterface
{
    public function __construct(
        private readonly EmployeeRepositoryInterface $repository,
        private readonly EmployeeTenurePolicyInterface $tenurePolicy,
    ) {}

    public function getAll(): array
    {
        $today = CarbonImmutable::now();

        return $this->repository->findAll()
            ->map(fn (Employee $employee) => $this->toDTO($employee, $today))
            ->all();
    }

    public function getById(int $id): EmployeeDTO
    {
        $employee = $this->repository->findById($id) ?? throw new EmployeeNotFoundException;

        return $this->toDTO($employee, CarbonImmutable::now());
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
