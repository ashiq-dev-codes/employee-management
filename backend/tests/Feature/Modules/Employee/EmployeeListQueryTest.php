<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Employee\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * GET /api/employees with its query: paging, search, filter, sort and their validation (spec §4).
 */
final class EmployeeListQueryTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-09 10:00:00');
        $this->actingAsAdmin();
    }

    public function test_pages_hold_20_by_default_and_meta_says_where_the_page_sits(): void
    {
        Employee::factory()->count(45)->create();

        $this->list()->assertJsonCount(20, 'data')
            ->assertJsonPath('meta', ['current_page' => 1, 'per_page' => 20, 'total' => 45, 'last_page' => 3]);
        $this->list(['page' => 3])->assertJsonCount(5, 'data')->assertJsonPath('meta.current_page', 3);
        $this->list(['page' => 4])->assertJsonCount(0, 'data')->assertJsonPath('meta.total', 45);
        $this->list(['per_page' => 100])->assertJsonCount(45, 'data')->assertJsonPath('meta.last_page', 1);
    }

    public function test_pages_never_repeat_or_skip_anyone_even_with_equal_names(): void
    {
        foreach (range(1, 7) as $i) {
            Employee::factory()->withUser(['name' => 'Same Name', 'email' => "same{$i}@example.com"])->create();
        }

        $ids = [...$this->list(['per_page' => 3])->json('data.*.id'), ...$this->list(['per_page' => 3, 'page' => 2])->json('data.*.id'), ...$this->list(['per_page' => 3, 'page' => 3])->json('data.*.id')];

        $this->assertSame(Employee::query()->orderBy('id')->pluck('id')->all(), $ids);
    }

    public function test_search_matches_name_email_designation_department_and_code_ignoring_case(): void
    {
        $asha = Employee::factory()->withUser(['name' => 'Asha Rao', 'email' => 'asha@example.com'])
            ->create(['designation' => 'Stylist', 'department' => 'Operations']);
        Employee::factory()->withUser(['name' => 'Rahul Menon', 'email' => 'rahul@example.com'])
            ->create(['designation' => 'Backend Engineer', 'department' => 'Engineering']);

        foreach (['asha', 'ASHA@EXAMPLE', 'stylist', 'operations', $asha->employee_code] as $term) {
            $this->assertSame(['Asha Rao'], $this->list(['search' => $term])->json('data.*.name'), $term);
        }
        $this->assertSame(['Rahul Menon'], $this->list(['search' => '  engineer '])->json('data.*.name'));
        $this->list(['search' => 'nobody'])->assertJsonCount(0, 'data')->assertJsonPath('meta.total', 0);
    }

    public function test_long_service_uses_the_section_2_rule(): void
    {
        Employee::factory()->joinedOn('2019-12-09')->withUser(['name' => 'Active 7 years'])->create();
        Employee::factory()->joinedOn('2021-12-08')->withUser(['name' => 'Active 5 years + 1 day'])->create();
        Employee::factory()->joinedOn('2021-12-09')->withUser(['name' => 'Active exactly 5 years'])->create();
        Employee::factory()->joinedOn('2016-12-09')->inactive()->withUser(['name' => 'Inactive 10 years'])->create();

        $this->assertSame(
            ['Active 5 years + 1 day', 'Active 7 years'],
            $this->list(['filter' => 'long_service'])->json('data.*.name'),
        );
    }

    public function test_active_and_inactive_filters(): void
    {
        Employee::factory()->withUser(['name' => 'Asha Rao'])->create();
        Employee::factory()->inactive()->withUser(['name' => 'Meera Iyer'])->create();

        $this->assertSame(['Asha Rao'], $this->list(['filter' => 'active'])->json('data.*.name'));
        $this->assertSame(['Meera Iyer'], $this->list(['filter' => 'inactive'])->json('data.*.name'));
        $this->list(['filter' => 'all'])->assertJsonCount(2, 'data');
    }

    public function test_sorts_by_name_longest_service_or_newest_with_name_ties(): void
    {
        Employee::factory()->joinedOn('2020-01-01')->withUser(['name' => 'Zara Khan'])->create();
        Employee::factory()->joinedOn('2015-01-01')->withUser(['name' => 'Meera Iyer'])->create();
        Employee::factory()->joinedOn('2020-01-01')->withUser(['name' => 'Asha Rao'])->create();

        $this->assertSame(['Asha Rao', 'Meera Iyer', 'Zara Khan'], $this->list()->json('data.*.name'));
        $this->assertSame(['Meera Iyer', 'Asha Rao', 'Zara Khan'], $this->list(['sort' => 'longest_service'])->json('data.*.name'));
        $this->assertSame(['Asha Rao', 'Zara Khan', 'Meera Iyer'], $this->list(['sort' => 'newest'])->json('data.*.name'));
    }

    /** @return iterable<string, array{array<string, mixed>, string, string}> */
    public static function badQueries(): iterable
    {
        yield 'page 0' => [['page' => 0], 'page', 'page must be a whole number of 1 or more.'];
        yield 'page not a number' => [['page' => 'two'], 'page', 'page must be a whole number of 1 or more.'];
        yield 'per_page 0' => [['per_page' => 0], 'per_page', 'per_page must be between 1 and 100.'];
        yield 'per_page 101' => [['per_page' => 101], 'per_page', 'per_page must be between 1 and 100.'];
        yield 'search too long' => [['search' => str_repeat('a', 101)], 'search', 'Search for at most 100 characters.'];
        yield 'unknown filter' => [['filter' => 'everyone'], 'filter', 'Choose a valid filter.'];
        yield 'unknown sort' => [['sort' => 'salary'], 'sort', 'Choose a valid sort.'];
    }

    /** @param  array<string, mixed>  $query */
    #[DataProvider('badQueries')]
    public function test_a_bad_query_gets_its_422(array $query, string $field, string $message): void
    {
        $this->getJson('/api/employees?'.http_build_query($query))
            ->assertUnprocessable()
            ->assertJsonPath("errors.{$field}", [$message]);
    }

    /** @param  array<string, mixed>  $query */
    private function list(array $query = []): TestResponse
    {
        return $this->getJson('/api/employees?'.http_build_query($query))->assertOk();
    }
}
