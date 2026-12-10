<?php

declare(strict_types=1);

namespace App\Modules\Auth\Database\Factories;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * Users for tests: an employee's user with no password by default, or an admin who can sign in.
 *
 * @extends Factory<User>
 */
final class UserFactory extends Factory
{
    public const ADMIN_PASSWORD = 'password';

    protected $model = User::class;

    public function definition(): array
    {
        return [
            'name' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'password' => null,
            'role' => UserRole::Employee,
        ];
    }

    public function admin(): self
    {
        return $this->state(['role' => UserRole::Admin, 'password' => self::ADMIN_PASSWORD]);
    }
}
