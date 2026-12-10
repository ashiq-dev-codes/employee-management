<?php

declare(strict_types=1);

namespace App\Modules\Employee\Repositories\Contracts;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\Models\Employee;
use Illuminate\Database\Eloquent\Collection;

interface EmployeeRepositoryInterface
{
    /** @return Collection<int, Employee> with their users, sorted by name */
    public function findAll(): Collection;

    public function findById(int $id): ?Employee;

    /** Creates the user (role employee, no password) and the employee in one transaction. */
    public function create(EmployeeData $data): Employee;

    /** Updates the user and the employee in one transaction. */
    public function update(Employee $employee, EmployeeData $data): Employee;

    /** Deletes the employee's user; the foreign key deletes the employee with it. */
    public function delete(Employee $employee): void;
}
