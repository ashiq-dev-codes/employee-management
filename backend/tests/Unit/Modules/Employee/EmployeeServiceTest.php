<?php

declare(strict_types=1);

namespace Tests\Unit\Modules\Employee;

use App\Modules\Employee\DTO\EmployeeData;
use App\Modules\Employee\DTO\EmployeeDTO;
use App\Modules\Employee\DTO\EmployeeListQuery;
use App\Modules\Employee\Enums\EmployeeFilter;
use App\Modules\Employee\Enums\EmployeeSort;
use App\Modules\Employee\Exceptions\EmployeeNotFoundException;
use App\Modules\Employee\Services\EmployeeService;
use App\Modules\Employee\Services\EmployeeTenurePolicy;
use Carbon\CarbonImmutable;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;
use Tests\Unit\Modules\Employee\Fakes\InMemoryEmployeeRepository;

/**
 * The employee service's own logic: it works out service and the highlight for today, and refuses unknown ids.
 * No database: the repository is in memory; the policy is the real, pure one.
 */
final class EmployeeServiceTest extends TestCase
{
    private InMemoryEmployeeRepository $repository;

    private EmployeeService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo(CarbonImmutable::parse('2026-12-11 10:00'));

        $this->repository = new InMemoryEmployeeRepository(
            InMemoryEmployeeRepository::employee(1, 'Asha Rao', '2019-08-10'),
            InMemoryEmployeeRepository::employee(2, 'Arjun Das', '2024-01-10'),
            InMemoryEmployeeRepository::employee(3, 'Ananya Bose', '2015-01-10', isActive: false),
        );
        $this->service = new EmployeeService($this->repository, new EmployeeTenurePolicy);
    }

    public function test_a_page_works_out_service_and_highlight_for_today(): void
    {
        $page = $this->service->paginate(new EmployeeListQuery(perPage: 2));

        $rows = array_map(
            fn (EmployeeDTO $dto) => [$dto->employee->user->name, $dto->yearsOfService, $dto->isHighlighted],
            $page->items(),
        );
        $this->assertSame([['Asha Rao', 7, true], ['Arjun Das', 2, false]], $rows);
        $this->assertSame(3, $page->total());
    }

    public function test_the_repository_filters_with_the_policy_cutoff_for_today(): void
    {
        $query = new EmployeeListQuery(filter: EmployeeFilter::LongService);

        $this->service->paginate($query);

        $this->assertSame([['query' => $query, 'cutoff' => '2021-12-11']], $this->repository->queries);
    }

    public function test_the_summary_counts_with_the_cutoff_and_lists_the_first_five_of_each(): void
    {
        $summary = $this->service->summary();

        $this->assertSame([3, 2, 1, 1], [$summary->total, $summary->active, $summary->inactive(), $summary->longService]);
        $this->assertSame([['name' => 'Engineering', 'total' => 3, 'longService' => 1]], $summary->departments);
        $this->assertSame(['2021-12-11', '2021-12-11'], $this->repository->countCutoffs);
        $this->assertSame(
            [[EmployeeFilter::LongService, EmployeeSort::LongestService, 5], [EmployeeFilter::All, EmployeeSort::Newest, 5]],
            array_map(fn (array $q) => [$q['query']->filter, $q['query']->sort, $q['query']->perPage], $this->repository->queries),
        );
        $this->assertCount(3, $summary->recentJoiners);
        $this->assertContainsOnlyInstancesOf(EmployeeDTO::class, $summary->longServiceEmployees);
    }

    public function test_get_by_id_returns_that_employee(): void
    {
        $dto = $this->service->getById(1);

        $this->assertSame('Asha Rao', $dto->employee->user->name);
        $this->assertTrue($dto->isHighlighted);
    }

    public function test_create_returns_the_new_employee_worked_out_for_today(): void
    {
        $dto = $this->service->create($this->data(joiningDate: '2026-12-11'));

        $this->assertSame(['create'], $this->repository->writes);
        $this->assertSame('Lina Haddad', $dto->employee->user->name);
        $this->assertSame(0, $dto->yearsOfService);
        $this->assertFalse($dto->isHighlighted);
    }

    public function test_update_recomputes_the_highlight_from_the_new_values(): void
    {
        $dto = $this->service->update(1, $this->data(joiningDate: '2019-08-10', isActive: false));

        $this->assertSame(['update 1'], $this->repository->writes);
        $this->assertFalse($dto->isHighlighted);
    }

    public function test_delete_removes_the_employee(): void
    {
        $this->service->delete(2);

        $this->assertSame(['delete 2'], $this->repository->writes);
        $this->assertNull($this->repository->findById(2));
    }

    /** @return array<string, array{string}> */
    public static function actionsOnAnUnknownId(): array
    {
        return ['show' => ['show'], 'update' => ['update'], 'delete' => ['delete']];
    }

    #[DataProvider('actionsOnAnUnknownId')]
    public function test_an_unknown_id_is_not_found_and_nothing_is_written(string $action): void
    {
        try {
            match ($action) {
                'show' => $this->service->getById(99),
                'update' => $this->service->update(99, $this->data()),
                'delete' => $this->service->delete(99),
            };
            $this->fail('Expected EmployeeNotFoundException.');
        } catch (EmployeeNotFoundException $e) {
            $this->assertSame('Employee not found.', $e->getMessage());
        }

        $this->assertSame([], $this->repository->writes);
    }

    private function data(string $joiningDate = '2020-01-01', bool $isActive = true): EmployeeData
    {
        return new EmployeeData(
            name: 'Lina Haddad',
            email: 'lina@example.com',
            designation: 'Product Designer',
            department: 'Design',
            joiningDate: CarbonImmutable::parse($joiningDate),
            isActive: $isActive,
        );
    }
}
