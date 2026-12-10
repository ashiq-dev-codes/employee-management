<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Models\User;
use App\Modules\Employee\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * POST, PUT and DELETE /api/employees as an admin: both tables written together, 404 for unknown ids (spec §4).
 */
final class EmployeeWriteApiTest extends TestCase
{
    use RefreshDatabase;

    private const BODY = [
        'name' => 'Lina Haddad',
        'email' => 'lina.haddad@example.com',
        'designation' => 'Product Designer',
        'department' => 'Product',
        'joining_date' => '2019-12-09',
        'is_active' => true,
    ];

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-10 10:00:00');
        $this->actingAsAdmin();
    }

    public function test_create_returns_201_with_the_generated_code_and_the_highlight(): void
    {
        $response = $this->postJson('/api/employees', self::BODY)->assertCreated();

        $id = $response->json('data.id');
        $response->assertExactJson([
            'status' => true,
            'message' => 'Employee added successfully.',
            'data' => [
                'id' => $id,
                'employee_code' => sprintf('EMP-%04d', $id),
                ...self::BODY,
                'years_of_service' => 7,
                'is_highlighted' => true,
            ],
        ]);
    }

    public function test_create_adds_a_user_with_role_employee_and_no_password(): void
    {
        $id = $this->postJson('/api/employees', self::BODY)->assertCreated()->json('data.id');

        $user = Employee::query()->findOrFail($id)->user;
        $this->assertSame('Lina Haddad', $user->name);
        $this->assertSame('lina.haddad@example.com', $user->email);
        $this->assertSame(UserRole::Employee, $user->role);
        $this->assertNull($user->password);
    }

    public function test_create_trims_text_lower_cases_the_email_and_ignores_other_fields(): void
    {
        $this->postJson('/api/employees', [
            ...self::BODY,
            'name' => '  Lina Haddad ',
            'email' => ' Lina.Haddad@Example.COM ',
            'designation' => ' Product Designer ',
            'employee_code' => 'EMP-9999',
            'role' => 'admin',
            'password' => 'let-me-in',
        ])
            ->assertCreated()
            ->assertJsonPath('data.name', 'Lina Haddad')
            ->assertJsonPath('data.email', 'lina.haddad@example.com')
            ->assertJsonPath('data.designation', 'Product Designer');

        $this->assertDatabaseMissing('employees', ['employee_code' => 'EMP-9999']);
        $this->assertDatabaseHas('users', ['email' => 'lina.haddad@example.com', 'role' => 'employee', 'password' => null]);
    }

    public function test_create_rejects_an_email_already_used_by_an_employee_or_an_admin(): void
    {
        $admin = User::factory()->admin()->create(['email' => 'boss@example.com']);
        Employee::factory()->withUser(['email' => 'asha.rao@example.com'])->create();

        foreach (['asha.rao@example.com', 'Asha.Rao@Example.com', $admin->email] as $email) {
            $this->postJson('/api/employees', [...self::BODY, 'email' => $email])
                ->assertUnprocessable()
                ->assertJsonPath('errors.email', ['This email is already in use.']);
        }

        $this->assertDatabaseCount('employees', 1);
    }

    public function test_update_changes_both_tables_and_keeps_the_employee_code(): void
    {
        $employee = Employee::factory()->withUser(['email' => 'old@example.com'])->create(['employee_code' => 'EMP-0007']);

        $this->putJson("/api/employees/{$employee->id}", [...self::BODY, 'is_active' => false, 'employee_code' => 'EMP-9999'])
            ->assertOk()
            ->assertExactJson([
                'status' => true,
                'message' => 'Employee updated successfully.',
                'data' => [
                    'id' => $employee->id,
                    'employee_code' => 'EMP-0007',
                    ...self::BODY,
                    'is_active' => false,
                    'years_of_service' => 7,
                    'is_highlighted' => false,
                ],
            ]);

        $this->assertDatabaseHas('users', ['id' => $employee->user_id, 'name' => 'Lina Haddad', 'email' => 'lina.haddad@example.com']);
        $this->assertDatabaseHas('employees', [
            'id' => $employee->id,
            'employee_code' => 'EMP-0007',
            'designation' => 'Product Designer',
            'department' => 'Product',
            'is_active' => false,
        ]);
    }

    public function test_update_may_keep_its_own_email_but_not_take_another_users(): void
    {
        $employee = Employee::factory()->withUser(['email' => 'lina.haddad@example.com'])->create();
        Employee::factory()->withUser(['email' => 'asha.rao@example.com'])->create();

        $this->putJson("/api/employees/{$employee->id}", self::BODY)->assertOk();

        $this->putJson("/api/employees/{$employee->id}", [...self::BODY, 'email' => 'asha.rao@example.com'])
            ->assertUnprocessable()
            ->assertJsonPath('errors.email', ['This email is already in use.']);
    }

    public function test_update_returns_404_for_an_unknown_id_even_with_an_invalid_body(): void
    {
        $notFound = ['status' => false, 'message' => 'Employee not found.', 'data' => null];

        $this->putJson('/api/employees/999', self::BODY)->assertNotFound()->assertExactJson($notFound);
        $this->putJson('/api/employees/999', [])->assertNotFound()->assertExactJson($notFound);
    }

    public function test_delete_removes_the_employee_and_its_user(): void
    {
        $employee = Employee::factory()->create();
        $other = Employee::factory()->create();

        $this->deleteJson("/api/employees/{$employee->id}")
            ->assertOk()
            ->assertExactJson(['status' => true, 'message' => 'Employee deleted successfully.', 'data' => null]);

        $this->assertDatabaseMissing('employees', ['id' => $employee->id]);
        $this->assertDatabaseMissing('users', ['id' => $employee->user_id]);
        $this->assertDatabaseHas('employees', ['id' => $other->id]);
        $this->assertDatabaseHas('users', ['id' => $other->user_id]);
    }

    public function test_delete_returns_404_for_an_unknown_id(): void
    {
        $this->deleteJson('/api/employees/999')
            ->assertNotFound()
            ->assertExactJson(['status' => false, 'message' => 'Employee not found.', 'data' => null]);
    }
}
