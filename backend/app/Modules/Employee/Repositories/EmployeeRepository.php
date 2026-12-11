<?php

declare(strict_types=1);

namespace App\Modules\Employee\Repositories;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Models\User;
use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\Enums\EmployeeFilter;
use App\Modules\Employee\Enums\EmployeeSort;
use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use Carbon\CarbonImmutable;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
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

    public function paginate(EmployeeListQuery $query, CarbonImmutable $highlightCutoff): LengthAwarePaginator
    {
        $builder = $this->model->newQuery()
            ->select('employees.*')
            ->join('users', 'users.id', '=', 'employees.user_id')
            ->with('user');

        if ($query->search !== null) {
            $this->whereMatches($builder, $query->search);
        }

        match ($query->filter) {
            EmployeeFilter::All => null,
            EmployeeFilter::LongService => $this->whereLongService($builder, $highlightCutoff),
            EmployeeFilter::Active => $builder->where('employees.is_active', true),
            EmployeeFilter::Inactive => $builder->where('employees.is_active', false),
        };

        match ($query->sort) {
            EmployeeSort::Name => null,
            EmployeeSort::LongestService => $builder->orderBy('employees.joining_date'),
            EmployeeSort::Newest => $builder->orderByDesc('employees.joining_date'),
        };

        // Name, then id: a stable order, so no employee shows on two pages.
        return $builder->orderBy('users.name')->orderBy('employees.id')
            ->paginate($query->perPage, ['employees.*'], 'page', $query->page);
    }

    public function counts(CarbonImmutable $highlightCutoff): array
    {
        return [
            'total' => $this->model->newQuery()->count(),
            'active' => $this->model->newQuery()->where('is_active', true)->count(),
            'longService' => $this->whereLongService($this->model->newQuery(), $highlightCutoff)->count(),
        ];
    }

    public function departmentCounts(CarbonImmutable $highlightCutoff): array
    {
        $longService = $this->whereLongService($this->model->newQuery(), $highlightCutoff)
            ->select('department', DB::raw('count(*) as total'))
            ->groupBy('department')
            ->pluck('total', 'department');

        return $this->model->newQuery()
            ->select('department', DB::raw('count(*) as total'))
            ->groupBy('department')
            ->orderByDesc('total')
            ->orderBy('department')
            ->get()
            ->map(fn (Employee $row): array => [
                'name' => $row->department,
                'total' => (int) $row->getAttribute('total'),
                'longService' => (int) ($longService[$row->department] ?? 0),
            ])
            ->all();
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

    /** @param  Builder<Employee>  $builder */
    private function whereMatches(Builder $builder, string $search): void
    {
        $term = "%{$search}%";

        $builder->where(fn (Builder $q) => $q
            ->whereLike('users.name', $term)
            ->orWhereLike('users.email', $term)
            ->orWhereLike('employees.designation', $term)
            ->orWhereLike('employees.department', $term)
            ->orWhereLike('employees.employee_code', $term));
    }

    /**
     * The tenure rule as a query: active and joined before the policy's cutoff.
     *
     * @param  Builder<Employee>  $builder
     * @return Builder<Employee>
     */
    private function whereLongService(Builder $builder, CarbonImmutable $highlightCutoff): Builder
    {
        return $builder->where('employees.is_active', true)
            ->whereDate('employees.joining_date', '<', $highlightCutoff->toDateString());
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
