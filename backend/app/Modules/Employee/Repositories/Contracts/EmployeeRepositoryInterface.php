<?php

declare(strict_types=1);

namespace App\Modules\Employee\Repositories\Contracts;

use App\Modules\Employee\Models\Employee;
use Illuminate\Database\Eloquent\Collection;

interface EmployeeRepositoryInterface
{
    /** @return Collection<int, Employee> sorted by name */
    public function findAll(): Collection;

    public function findById(int $id): ?Employee;
}
