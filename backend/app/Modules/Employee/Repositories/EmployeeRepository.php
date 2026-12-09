<?php

declare(strict_types=1);

namespace App\Modules\Employee\Repositories;

use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use Illuminate\Database\Eloquent\Collection;

/**
 * Database queries for employees. No business logic.
 */
final class EmployeeRepository implements EmployeeRepositoryInterface
{
    public function __construct(private readonly Employee $model) {}

    public function findAll(): Collection
    {
        return $this->model->newQuery()->orderBy('name')->orderBy('id')->get();
    }

    public function findById(int $id): ?Employee
    {
        return $this->model->newQuery()->find($id);
    }
}
