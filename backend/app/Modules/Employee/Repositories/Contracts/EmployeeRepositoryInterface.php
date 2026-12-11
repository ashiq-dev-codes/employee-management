<?php

declare(strict_types=1);

namespace App\Modules\Employee\Repositories\Contracts;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

/**
 * Employee queries. $highlightCutoff comes from the tenure policy: active employees who joined before it are long service.
 */
interface EmployeeRepositoryInterface
{
    /** @return LengthAwarePaginator<int, Employee> one page matching the query, with their users */
    public function paginate(EmployeeListQuery $query, CarbonImmutable $highlightCutoff): LengthAwarePaginator;

    /** @return array{total: int, active: int, longService: int} */
    public function counts(CarbonImmutable $highlightCutoff): array;

    /** @return list<array{name: string, total: int, longService: int}> by head count, then name */
    public function departmentCounts(CarbonImmutable $highlightCutoff): array;

    public function findById(int $id): ?Employee;

    /** Creates the user (role employee, no password) and the employee in one transaction. */
    public function create(EmployeeData $data): Employee;

    /** Updates the user and the employee in one transaction. */
    public function update(Employee $employee, EmployeeData $data): Employee;

    /** Deletes the employee's user; the foreign key deletes the employee with it. */
    public function delete(Employee $employee): void;
}
