<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Auth\Models\User;
use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Providers\EmployeeServiceProvider;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use RuntimeException;
use Tests\TestCase;

/**
 * GET /api/employees (first page) and /api/employees/{id} end to end as an admin: route, module, database, envelope (spec §4).
 */
final class EmployeeApiTest extends TestCase
{
    use RefreshDatabase;

    private const EMPLOYEE_KEYS = [
        'id',
        'employee_code',
        'name',
        'email',
        'designation',
        'department',
        'joining_date',
        'is_active',
        'years_of_service',
        'is_highlighted',
    ];

    private const META_KEYS = ['current_page', 'per_page', 'total', 'last_page'];

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-09 10:00:00');
        $this->actingAsAdmin();
    }

    public function test_list_returns_employees_sorted_by_name_with_the_spec_shape(): void
    {
        Employee::factory()->withUser(['name' => 'Zara Khan'])->create();
        Employee::factory()->withUser(['name' => 'Asha Rao'])->create();
        Employee::factory()->withUser(['name' => 'Meera Iyer'])->create();

        $response = $this->getJson('/api/employees');

        $response->assertOk()
            ->assertExactJsonStructure(['status', 'message', 'data' => ['*' => self::EMPLOYEE_KEYS], 'meta' => self::META_KEYS])
            ->assertJson(['status' => true, 'message' => 'Employees retrieved successfully.'])
            ->assertJsonCount(3, 'data');
        $this->assertSame(['Asha Rao', 'Meera Iyer', 'Zara Khan'], $response->json('data.*.name'));
    }

    public function test_list_highlights_only_active_employees_with_more_than_5_years(): void
    {
        Employee::factory()->joinedOn('2019-12-09')->withUser(['name' => 'Active 7 years'])->create();
        Employee::factory()->joinedOn('2021-12-09')->withUser(['name' => 'Active exactly 5 years'])->create();
        Employee::factory()->joinedOn('2021-12-08')->withUser(['name' => 'Active 5 years + 1 day'])->create();
        Employee::factory()->joinedOn('2016-12-09')->inactive()->withUser(['name' => 'Inactive 10 years'])->create();
        Employee::factory()->joinedOn('2027-01-09')->withUser(['name' => 'Joins next month'])->create();

        $byName = collect($this->getJson('/api/employees')->assertOk()->json('data'))->keyBy('name');

        $this->assertTrue($byName['Active 7 years']['is_highlighted']);
        $this->assertFalse($byName['Active exactly 5 years']['is_highlighted']);
        $this->assertTrue($byName['Active 5 years + 1 day']['is_highlighted']);
        $this->assertFalse($byName['Inactive 10 years']['is_highlighted']);
        $this->assertFalse($byName['Joins next month']['is_highlighted']);
        $this->assertSame(0, $byName['Joins next month']['years_of_service']);
    }

    public function test_list_is_empty_when_there_are_no_employees(): void
    {
        $this->getJson('/api/employees')->assertOk()->assertExactJson([
            'status' => true,
            'message' => 'Employees retrieved successfully.',
            'data' => [],
            'meta' => ['current_page' => 1, 'per_page' => 20, 'total' => 0, 'last_page' => 1],
        ]);
    }

    public function test_list_leaves_out_admins_because_they_have_no_employee_record(): void
    {
        Employee::factory()->create();

        $this->getJson('/api/employees')->assertOk()->assertJsonCount(1, 'data');
    }

    public function test_show_returns_one_employee(): void
    {
        $employee = Employee::factory()
            ->joinedOn('2019-12-09')
            ->withUser(['name' => 'Asha Rao', 'email' => 'asha.rao@example.com'])
            ->create([
                'employee_code' => 'EMP-0001',
                'designation' => 'Engineering Manager',
                'department' => 'Engineering',
            ]);

        $this->getJson("/api/employees/{$employee->id}")
            ->assertOk()
            ->assertExactJson([
                'status' => true,
                'message' => 'Employee retrieved successfully.',
                'data' => [
                    'id' => $employee->id,
                    'employee_code' => 'EMP-0001',
                    'name' => 'Asha Rao',
                    'email' => 'asha.rao@example.com',
                    'designation' => 'Engineering Manager',
                    'department' => 'Engineering',
                    'joining_date' => '2019-12-09',
                    'is_active' => true,
                    'years_of_service' => 7,
                    'is_highlighted' => true,
                ],
            ]);
    }

    public function test_show_returns_404_for_an_unknown_id(): void
    {
        $this->getJson('/api/employees/999')
            ->assertNotFound()
            ->assertExactJson(['status' => false, 'message' => 'Employee not found.', 'data' => null]);
    }

    public function test_show_returns_404_for_a_non_numeric_id(): void
    {
        $this->getJson('/api/employees/abc')->assertNotFound()->assertJson(['status' => false, 'data' => null]);
    }

    public function test_unknown_routes_and_wrong_methods_use_the_error_envelope(): void
    {
        $this->getJson('/api/nope')
            ->assertNotFound()
            ->assertExactJsonStructure(['status', 'message', 'data'])
            ->assertJson(['status' => false, 'data' => null]);

        $this->deleteJson('/api/employees')
            ->assertMethodNotAllowed()
            ->assertJson(['status' => false, 'data' => null])
            ->assertHeader('Allow');
    }

    public function test_request_61_from_one_user_gets_429_while_another_user_is_unaffected(): void
    {
        $first = User::factory()->admin()->create();
        $second = User::factory()->admin()->create();

        Sanctum::actingAs($first);
        for ($i = 0; $i < EmployeeServiceProvider::REQUESTS_PER_MINUTE; $i++) {
            $this->getJson('/api/employees')->assertOk();
        }

        $this->getJson('/api/employees')
            ->assertTooManyRequests()
            ->assertExactJson(['status' => false, 'message' => 'Too Many Attempts.', 'data' => null])
            ->assertHeader('Retry-After');

        Sanctum::actingAs($second);
        $this->getJson('/api/employees')->assertOk();

        $this->travel(61)->seconds();
        Sanctum::actingAs($first);
        $this->getJson('/api/employees')->assertOk();
    }

    public function test_unexpected_errors_hide_their_details_outside_debug(): void
    {
        config(['app.debug' => false]);
        $this->mock(EmployeeServiceInterface::class)
            ->shouldReceive('paginate')
            ->andThrow(new RuntimeException('SQLSTATE secret details'));

        $this->getJson('/api/employees')
            ->assertInternalServerError()
            ->assertExactJson([
                'status' => false,
                'message' => 'Something went wrong on our side. Please try again.',
                'data' => null,
            ]);
    }
}
