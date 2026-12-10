<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

/**
 * The v1 → v2 data migration (spec §3): v1 names and emails move into users, and down() puts them back.
 */
final class MoveEmployeesToUsersMigrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_v1_employees_get_users_with_their_names_and_emails_and_down_puts_them_back(): void
    {
        $this->rollBackTheMove();
        $this->insertV1Employees();

        $this->artisan('migrate')->assertSuccessful();

        $this->assertFalse(Schema::hasColumns('employees', ['name']));
        $this->assertFalse(Schema::hasColumns('employees', ['email']));
        $this->assertSame(
            [
                ['EMP-0001', 'Asha Rao', 'asha.rao@example.com', 'employee', null],
                ['EMP-0002', 'Meera Iyer', 'meera.iyer@example.com', 'employee', null],
            ],
            DB::table('employees')
                ->join('users', 'users.id', '=', 'employees.user_id')
                ->orderBy('employees.id')
                ->get(['employee_code', 'users.name', 'users.email', 'users.role', 'users.password'])
                ->map(fn (object $row) => array_values((array) $row))
                ->all(),
        );

        $this->rollBackTheMove();

        $this->assertFalse(Schema::hasColumn('employees', 'user_id'));
        $this->assertSame(
            [['EMP-0001', 'Asha Rao', 'asha.rao@example.com'], ['EMP-0002', 'Meera Iyer', 'meera.iyer@example.com']],
            DB::table('employees')->orderBy('id')->get(['employee_code', 'name', 'email'])
                ->map(fn (object $row) => array_values((array) $row))
                ->all(),
        );
        $this->assertDatabaseCount('users', 0);
    }

    // The move is the newest migration, so one step back is the v1 schema (with the users table already there).
    private function rollBackTheMove(): void
    {
        $this->artisan('migrate:rollback', ['--step' => 1])->assertSuccessful();
    }

    private function insertV1Employees(): void
    {
        $row = ['department' => 'Operations', 'is_active' => true, 'created_at' => now(), 'updated_at' => now()];

        DB::table('employees')->insert([
            [...$row, 'employee_code' => 'EMP-0001', 'name' => 'Asha Rao', 'email' => 'Asha.Rao@example.com', 'designation' => 'Manager', 'joining_date' => '2018-04-12'],
            [...$row, 'employee_code' => 'EMP-0002', 'name' => 'Meera Iyer', 'email' => 'meera.iyer@example.com', 'designation' => 'Lead', 'joining_date' => '2016-12-09'],
        ]);
    }
}
