<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Employee\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Every row of the spec §4 validation table, on create and on update, with "today" frozen at 10 Dec 2026.
 */
final class EmployeeValidationTest extends TestCase
{
    use RefreshDatabase;

    private const BODY = [
        'name' => 'Lina Haddad',
        'email' => 'lina.haddad@example.com',
        'designation' => 'Product Designer',
        'department' => 'Product',
        'joining_date' => '2026-12-10',
        'is_active' => true,
    ];

    private const DATE_RANGE = 'Enter a date between 1 Jan 1950 and one year from today.';

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-10 10:00:00');
        $this->actingAsAdmin();
    }

    /** @return array<string, array{string, mixed, string}> field, value (null = left out), message */
    public static function invalidFields(): array
    {
        return [
            'name missing' => ['name', null, 'Enter a name.'],
            'name not text' => ['name', 123, 'Enter a name.'],
            'name 1 character' => ['name', 'A', 'The name must be between 2 and 100 characters.'],
            'name 1 character after trimming' => ['name', '  A  ', 'The name must be between 2 and 100 characters.'],
            'name 101 characters' => ['name', str_repeat('a', 101), 'The name must be between 2 and 100 characters.'],
            'email missing' => ['email', null, 'Enter an email address.'],
            'email blank' => ['email', '   ', 'Enter an email address.'],
            'email malformed' => ['email', 'not-an-email', 'Enter a valid email address.'],
            'email over 255 characters' => ['email', str_repeat('a', 250).'@example.com', 'Enter a valid email address.'],
            'designation missing' => ['designation', null, 'Enter a designation.'],
            'designation 101 characters' => ['designation', str_repeat('a', 101), 'The designation field must not be greater than 100 characters.'],
            'department missing' => ['department', null, 'Enter a department.'],
            'department 101 characters' => ['department', str_repeat('a', 101), 'The department field must not be greater than 100 characters.'],
            'joining date missing' => ['joining_date', null, 'Enter a joining date.'],
            'joining date not YYYY-MM-DD' => ['joining_date', '10/12/2026', 'Enter a joining date.'],
            'joining date impossible' => ['joining_date', '2026-02-30', 'Enter a joining date.'],
            'joining date before 1950' => ['joining_date', '1949-12-31', self::DATE_RANGE],
            'joining date over a year ahead' => ['joining_date', '2027-12-11', self::DATE_RANGE],
            'active missing' => ['is_active', null, 'Choose whether the employee is active.'],
            'active not a boolean' => ['is_active', 'maybe', 'Choose whether the employee is active.'],
        ];
    }

    #[DataProvider('invalidFields')]
    public function test_create_rejects_an_invalid_field_with_its_message(string $field, mixed $value, string $message): void
    {
        $this->postJson('/api/employees', $this->bodyWith($field, $value))
            ->assertUnprocessable()
            ->assertJson(['status' => false, 'data' => null])
            ->assertJsonPath("errors.{$field}", [$message]);

        $this->assertDatabaseCount('employees', 0);
    }

    #[DataProvider('invalidFields')]
    public function test_update_rejects_an_invalid_field_with_its_message(string $field, mixed $value, string $message): void
    {
        $employee = Employee::factory()->create();

        $this->putJson("/api/employees/{$employee->id}", $this->bodyWith($field, $value))
            ->assertUnprocessable()
            ->assertJsonPath("errors.{$field}", [$message]);
    }

    public function test_the_joining_date_range_includes_both_ends(): void
    {
        $this->postJson('/api/employees', [...self::BODY, 'joining_date' => '1950-01-01'])->assertCreated();
        $this->postJson('/api/employees', [...self::BODY, 'email' => 'next.year@example.com', 'joining_date' => '2027-12-10'])
            ->assertCreated()
            ->assertJsonPath('data.years_of_service', 0)
            ->assertJsonPath('data.is_highlighted', false);
    }

    public function test_every_invalid_field_is_reported_at_once(): void
    {
        $this->postJson('/api/employees', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['name', 'email', 'designation', 'department', 'joining_date', 'is_active']);
    }

    /** @return array<string, mixed> */
    private function bodyWith(string $field, mixed $value): array
    {
        $body = self::BODY;
        unset($body[$field]);

        return $value === null ? $body : [...$body, $field => $value];
    }
}
