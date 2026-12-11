<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Employee\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * GET /api/employees/summary: the counts, departments and two short lists of spec §4.
 */
final class EmployeeSummaryApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-09 10:00:00');
        $this->actingAsAdmin();
    }

    public function test_counts_departments_and_the_first_five_of_each_list(): void
    {
        foreach (range(1, 6) as $years) {
            Employee::factory()->joinedOn((2020 - $years).'-01-01')
                ->withUser(['name' => "Veteran {$years}"])->create(['department' => 'Engineering']);
        }
        Employee::factory()->joinedOn('2026-11-01')->withUser(['name' => 'Newest'])->create(['department' => 'Sales']);
        Employee::factory()->joinedOn('2010-01-01')->inactive()->withUser(['name' => 'Gone'])->create(['department' => 'Sales']);
        Employee::factory()->joinedOn('2025-01-01')->withUser(['name' => 'Recent'])->create(['department' => 'Product']);

        $response = $this->getJson('/api/employees/summary')->assertOk()
            ->assertJson(['status' => true, 'message' => 'Summary retrieved successfully.'])
            ->assertJsonPath('data.total', 9)
            ->assertJsonPath('data.active', 8)
            ->assertJsonPath('data.inactive', 1)
            ->assertJsonPath('data.long_service', 6)
            ->assertJsonPath('data.departments', [
                ['name' => 'Engineering', 'total' => 6, 'long_service' => 6],
                ['name' => 'Sales', 'total' => 2, 'long_service' => 0],
                ['name' => 'Product', 'total' => 1, 'long_service' => 0],
            ]);

        $this->assertSame(
            ['Veteran 6', 'Veteran 5', 'Veteran 4', 'Veteran 3', 'Veteran 2'],
            $response->json('data.long_service_employees.*.name'),
        );
        $this->assertSame(
            ['Newest', 'Recent', 'Veteran 1', 'Veteran 2', 'Veteran 3'],
            $response->json('data.recent_joiners.*.name'),
        );
        $this->assertTrue($response->json('data.long_service_employees.0.is_highlighted'));
    }

    public function test_an_empty_company_gives_zeros_and_empty_lists(): void
    {
        $this->getJson('/api/employees/summary')->assertOk()->assertJsonPath('data', [
            'total' => 0,
            'active' => 0,
            'inactive' => 0,
            'long_service' => 0,
            'departments' => [],
            'long_service_employees' => [],
            'recent_joiners' => [],
        ]);
    }
}
