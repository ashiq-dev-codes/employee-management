<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Employee\Models\Employee;
use App\Modules\Employee\Providers\EmployeeServiceProvider;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use Illuminate\Foundation\Testing\RefreshDatabase;
use RuntimeException;
use Tests\TestCase;

/**
 * GET /api/employees and /api/employees/{id} end to end: route, module, database, envelope (spec §4).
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

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-09 10:00:00');
    }

    public function test_list_returns_every_employee_sorted_by_name_with_the_spec_shape(): void
    {
        Employee::factory()->create(['name' => 'Zara Khan']);
        Employee::factory()->create(['name' => 'Asha Rao']);
        Employee::factory()->create(['name' => 'Meera Iyer']);

        $response = $this->getJson('/api/employees');

        $response->assertOk()
            ->assertExactJsonStructure(['status', 'message', 'data' => ['*' => self::EMPLOYEE_KEYS]])
            ->assertJson(['status' => true, 'message' => 'Employees retrieved successfully.'])
            ->assertJsonCount(3, 'data');
        $this->assertSame(['Asha Rao', 'Meera Iyer', 'Zara Khan'], $response->json('data.*.name'));
    }

    public function test_list_highlights_only_active_employees_with_more_than_5_years(): void
    {
        Employee::factory()->joinedOn('2019-12-09')->create(['name' => 'Active 7 years']);
        Employee::factory()->joinedOn('2021-12-09')->create(['name' => 'Active exactly 5 years']);
        Employee::factory()->joinedOn('2021-12-08')->create(['name' => 'Active 5 years + 1 day']);
        Employee::factory()->joinedOn('2016-12-09')->inactive()->create(['name' => 'Inactive 10 years']);
        Employee::factory()->joinedOn('2027-01-09')->create(['name' => 'Joins next month']);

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
        ]);
    }

    public function test_show_returns_one_employee(): void
    {
        $employee = Employee::factory()->joinedOn('2019-12-09')->create([
            'employee_code' => 'EMP-0001',
            'name' => 'Asha Rao',
            'email' => 'asha.rao@example.com',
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

        $this->postJson('/api/employees')
            ->assertMethodNotAllowed()
            ->assertJson(['status' => false, 'data' => null])
            ->assertHeader('Allow');
    }

    public function test_too_many_requests_get_429_in_the_envelope_until_the_minute_passes(): void
    {
        for ($i = 0; $i < EmployeeServiceProvider::REQUESTS_PER_MINUTE; $i++) {
            $this->getJson('/api/employees')->assertOk();
        }

        $this->getJson('/api/employees')
            ->assertTooManyRequests()
            ->assertExactJson(['status' => false, 'message' => 'Too Many Attempts.', 'data' => null])
            ->assertHeader('Retry-After');

        $this->travel(61)->seconds();
        $this->getJson('/api/employees')->assertOk();
    }

    public function test_unexpected_errors_hide_their_details_outside_debug(): void
    {
        config(['app.debug' => false]);
        $this->mock(EmployeeServiceInterface::class)
            ->shouldReceive('getAll')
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
