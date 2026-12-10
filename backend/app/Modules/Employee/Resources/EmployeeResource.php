<?php

declare(strict_types=1);

namespace App\Modules\Employee\Resources;

use App\Modules\Employee\DTO\EmployeeDTO;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The employee JSON shape of spec §4.
 *
 * @property EmployeeDTO $resource
 */
final class EmployeeResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $employee = $this->resource->employee;

        return [
            'id' => $employee->id,
            'employee_code' => $employee->employee_code,
            'name' => $employee->user->name,
            'email' => $employee->user->email,
            'designation' => $employee->designation,
            'department' => $employee->department,
            'joining_date' => $employee->joining_date->toDateString(),
            'is_active' => $employee->is_active,
            'years_of_service' => $this->resource->yearsOfService,
            'is_highlighted' => $this->resource->isHighlighted,
        ];
    }
}
