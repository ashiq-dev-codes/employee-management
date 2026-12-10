<?php

declare(strict_types=1);

namespace Tests;

use App\Modules\Auth\Models\User;
use Illuminate\Foundation\Testing\TestCase as BaseTestCase;
use Laravel\Sanctum\Sanctum;

/**
 * Base for every test: Laravel's test case plus sign-in helpers for the admin-only API.
 */
abstract class TestCase extends BaseTestCase
{
    protected function actingAsAdmin(): User
    {
        $admin = User::factory()->admin()->create();
        Sanctum::actingAs($admin);

        return $admin;
    }

    protected function actingAsEmployeeUser(): User
    {
        $user = User::factory()->create();
        Sanctum::actingAs($user);

        return $user;
    }
}
