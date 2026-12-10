<?php

declare(strict_types=1);

namespace App\Modules\Employee\Repositories;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Models\User;
use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

/**
 * Database queries for employees and the users behind them. No business logic.
 */
final class EmployeeRepository implements EmployeeRepositoryInterface
{
    private const CODE_FORMAT = 'EMP-%04d';

    public function __construct(
        private readonly Employee $model,
        private readonly User $users,
    ) {}

    public function findAll(): Collection
    {
        return $this->model->newQuery()
            ->select('employees.*')
            ->join('users', 'users.id', '=', 'employees.user_id')
            ->orderBy('users.name')
            ->orderBy('employees.id')
            ->with('user')
            ->get();
    }

    public function findById(int $id): ?Employee
    {
        return $this->model->newQuery()->with('user')->find($id);
    }

    public function create(EmployeeData $data): Employee
    {
        return DB::transaction(function () use ($data): Employee {
            $user = $this->users->newQuery()->create([...$this->userAttributes($data), 'role' => UserRole::Employee]);

            // The code is built from the id, which exists only after the insert: a unique placeholder until then.
            $employee = $this->model->newQuery()->create([
                ...$this->employeeAttributes($data),
                'user_id' => $user->id,
                'employee_code' => (string) Str::uuid(),
            ]);
            $employee->update(['employee_code' => sprintf(self::CODE_FORMAT, $employee->id)]);

            return $employee->setRelation('user', $user);
        });
    }

    public function update(Employee $employee, EmployeeData $data): Employee
    {
        DB::transaction(function () use ($employee, $data): void {
            $employee->user->update($this->userAttributes($data));
            $employee->update($this->employeeAttributes($data));
        });

        return $employee;
    }

    public function delete(Employee $employee): void
    {
        $employee->user->delete();
    }

    /** @return array{name: string, email: string} */
    private function userAttributes(EmployeeData $data): array
    {
        return ['name' => $data->name, 'email' => $data->email];
    }

    /** @return array<string, mixed> */
    private function employeeAttributes(EmployeeData $data): array
    {
        return [
            'designation' => $data->designation,
            'department' => $data->department,
            'joining_date' => $data->joiningDate->toDateString(),
            'is_active' => $data->isActive,
        ];
    }
}
