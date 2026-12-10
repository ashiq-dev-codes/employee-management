<?php

declare(strict_types=1);

namespace App\Modules\Employee\Database\Factories;

use App\Modules\Auth\Models\User;
use App\Modules\Employee\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * Random but valid employees for tests, each with its own user (role employee, no password).
 *
 * @extends Factory<Employee>
 */
final class EmployeeFactory extends Factory
{
    protected $model = Employee::class;

    public function definition(): array
    {
        return [
            'user_id' => User::factory(),
            'employee_code' => fake()->unique()->numerify('EMP-####'),
            'designation' => fake()->jobTitle(),
            'department' => fake()->randomElement(['Engineering', 'Product', 'Operations', 'Sales', 'Support']),
            'joining_date' => fake()->dateTimeBetween('-12 years', '-1 month')->format('Y-m-d'),
            'is_active' => true,
        ];
    }

    /** @param  array<string, mixed>  $attributes  User columns, e.g. name and email. */
    public function withUser(array $attributes): self
    {
        return $this->for(User::factory()->state($attributes));
    }

    public function inactive(): self
    {
        return $this->state(['is_active' => false]);
    }

    public function joinedOn(string $date): self
    {
        return $this->state(['joining_date' => $date]);
    }
}
