<?php

declare(strict_types=1);

namespace App\Modules\Employee\Database\Factories;

use App\Modules\Employee\Models\Employee;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * Random but valid employees for tests.
 *
 * @extends Factory<Employee>
 */
final class EmployeeFactory extends Factory
{
    protected $model = Employee::class;

    public function definition(): array
    {
        return [
            'employee_code' => fake()->unique()->numerify('EMP-####'),
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'designation' => fake()->jobTitle(),
            'department' => fake()->randomElement(['Engineering', 'Product', 'Operations', 'Sales', 'Support']),
            'joining_date' => fake()->dateTimeBetween('-12 years', '-1 month')->format('Y-m-d'),
            'is_active' => true,
        ];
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
