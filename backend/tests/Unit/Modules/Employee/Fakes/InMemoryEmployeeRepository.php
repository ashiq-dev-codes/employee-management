<?php

declare(strict_types=1);

namespace Tests\Unit\Modules\Employee\Fakes;

use App\Modules\Auth\Models\User;
use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use Carbon\CarbonImmutable;
use Illuminate\Pagination\LengthAwarePaginator;

/**
 * The employee repository in an array, for service unit tests: no database, every write and list query is recorded.
 * Filtering and sorting are the real repository's job (feature tests); here a page is the employees in order.
 */
final class InMemoryEmployeeRepository implements EmployeeRepositoryInterface
{
    /** @var list<string> e.g. "create", "update 1", "delete 1" */
    public array $writes = [];

    /** @var list<array{query: EmployeeListQuery, cutoff: string}> */
    public array $queries = [];

    /** @var list<string> the cutoff each count was asked with */
    public array $countCutoffs = [];

    /** @var array<int, Employee> */
    private array $employees = [];

    public function __construct(Employee ...$employees)
    {
        foreach ($employees as $employee) {
            $this->employees[$employee->id] = $employee;
        }
    }

    public static function employee(int $id, string $name, string $joiningDate, bool $isActive = true): Employee
    {
        $employee = new Employee(['joining_date' => $joiningDate, 'is_active' => $isActive, 'department' => 'Engineering']);
        $employee->id = $id;
        $employee->setRelation('user', new User(['name' => $name]));

        return $employee;
    }

    public function paginate(EmployeeListQuery $query, CarbonImmutable $highlightCutoff): LengthAwarePaginator
    {
        $this->queries[] = ['query' => $query, 'cutoff' => $highlightCutoff->toDateString()];
        $all = array_values($this->employees);

        return new LengthAwarePaginator(
            array_slice($all, ($query->page - 1) * $query->perPage, $query->perPage),
            count($all),
            $query->perPage,
            $query->page,
        );
    }

    public function counts(CarbonImmutable $highlightCutoff): array
    {
        $this->countCutoffs[] = $highlightCutoff->toDateString();

        return ['total' => 3, 'active' => 2, 'longService' => 1];
    }

    public function departmentCounts(CarbonImmutable $highlightCutoff): array
    {
        $this->countCutoffs[] = $highlightCutoff->toDateString();

        return [['name' => 'Engineering', 'total' => 3, 'longService' => 1]];
    }

    public function findById(int $id): ?Employee
    {
        return $this->employees[$id] ?? null;
    }

    public function create(EmployeeData $data): Employee
    {
        $this->writes[] = 'create';
        $employee = self::employee(count($this->employees) + 1, $data->name, $data->joiningDate->toDateString(), $data->isActive);

        return $this->employees[$employee->id] = $employee;
    }

    public function update(Employee $employee, EmployeeData $data): Employee
    {
        $this->writes[] = "update {$employee->id}";
        $employee->fill(['joining_date' => $data->joiningDate->toDateString(), 'is_active' => $data->isActive]);

        return $employee;
    }

    public function delete(Employee $employee): void
    {
        $this->writes[] = "delete {$employee->id}";
        unset($this->employees[$employee->id]);
    }
}
