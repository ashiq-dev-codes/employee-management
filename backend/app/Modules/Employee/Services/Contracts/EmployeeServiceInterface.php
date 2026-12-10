<?php

declare(strict_types=1);

namespace App\Modules\Employee\Services\Contracts;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeDTO;
use App\Modules\Employee\Exceptions\EmployeeNotFoundException;

interface EmployeeServiceInterface
{
    /** @return list<EmployeeDTO> sorted by name */
    public function getAll(): array;

    /** @throws EmployeeNotFoundException */
    public function getById(int $id): EmployeeDTO;

    public function create(EmployeeData $data): EmployeeDTO;

    /** @throws EmployeeNotFoundException */
    public function update(int $id, EmployeeData $data): EmployeeDTO;

    /** @throws EmployeeNotFoundException */
    public function delete(int $id): void;
}
