<?php

declare(strict_types=1);

namespace App\Modules\Employee\Services\Contracts;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeDTO;
use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\DTO\EmployeeSummaryDTO;
use App\Modules\Employee\Exceptions\EmployeeNotFoundException;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;

interface EmployeeServiceInterface
{
    /** @return LengthAwarePaginator<int, EmployeeDTO> one page, worked out for today */
    public function paginate(EmployeeListQuery $query): LengthAwarePaginator;

    public function summary(): EmployeeSummaryDTO;

    /** @throws EmployeeNotFoundException */
    public function getById(int $id): EmployeeDTO;

    public function create(EmployeeData $data): EmployeeDTO;

    /** @throws EmployeeNotFoundException */
    public function update(int $id, EmployeeData $data): EmployeeDTO;

    /** @throws EmployeeNotFoundException */
    public function delete(int $id): void;
}
