<?php

declare(strict_types=1);

namespace App\Modules\Employee\Requests;

/**
 * POST /api/employees: the shared employee rules, with the email unique among all users.
 */
final class StoreEmployeeRequest extends EmployeeRequest
{
    /** @return array<string, list<mixed>> */
    public function rules(): array
    {
        return $this->employeeRules(null);
    }
}
