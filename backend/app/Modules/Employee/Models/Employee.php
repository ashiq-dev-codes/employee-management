<?php

declare(strict_types=1);

namespace App\Modules\Employee\Models;

use App\Modules\Auth\Models\User;
use App\Modules\Employee\Database\Factories\EmployeeFactory;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Attributes\UseFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * An employee row of the `employees` table: the HR record. Its name and email live on its user.
 *
 * @property int $id
 * @property int $user_id
 * @property string $employee_code
 * @property string $designation
 * @property string $department
 * @property CarbonImmutable $joining_date
 * @property bool $is_active
 * @property User $user
 */
#[UseFactory(EmployeeFactory::class)]
class Employee extends Model
{
    /** @use HasFactory<EmployeeFactory> */
    use HasFactory;

    protected $fillable = [
        'user_id',
        'employee_code',
        'designation',
        'department',
        'joining_date',
        'is_active',
    ];

    /** @return BelongsTo<User, $this> */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    protected function casts(): array
    {
        return [
            'joining_date' => 'immutable_date',
            'is_active' => 'boolean',
        ];
    }
}
