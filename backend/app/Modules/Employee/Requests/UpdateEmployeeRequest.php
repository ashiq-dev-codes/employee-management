<?php

declare(strict_types=1);

namespace App\Modules\Employee\Requests;

use App\Modules\Employee\Exceptions\EmployeeNotFoundException;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;

/**
 * PUT /api/employees/{id}: the shared employee rules, letting the employee keep its own email.
 */
final class UpdateEmployeeRequest extends EmployeeRequest
{
    /** @return array<string, list<mixed>> */
    public function rules(EmployeeRepositoryInterface $employees): array
    {
        // An unknown id is a 404 before the body is checked, as for show and delete.
        $employee = $employees->findById((int) $this->route('id')) ?? throw new EmployeeNotFoundException;

        return $this->employeeRules($employee->user_id);
    }
}
