<?php

declare(strict_types=1);

namespace App\Modules\Employee\Models;

use App\Modules\Employee\Database\Factories\EmployeeFactory;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

/**
 * An employee row of the `employees` table.
 *
 * @property int $id
 * @property string $employee_code
 * @property string $name
 * @property string $email
 * @property string $designation
 * @property string $department
 * @property CarbonImmutable $joining_date
 * @property bool $is_active
 */
#[UseFactory(EmployeeFactory::class)]
class Employee extends Model
{
    /** @use HasFactory<EmployeeFactory> */
    use HasFactory;

    protected $fillable = [
        'employee_code',
        'name',
        'email',
        'designation',
        'department',
        'joining_date',
        'is_active',
    ];

    protected function casts(): array
    {
        return [
            'joining_date' => 'immutable_date',
            'is_active' => 'boolean',
        ];
    }
}
