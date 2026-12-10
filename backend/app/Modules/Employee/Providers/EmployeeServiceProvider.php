<?php

declare(strict_types=1);

namespace App\Modules\Employee\Providers;

use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use App\Modules\Employee\Repositories\EmployeeRepository;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use App\Modules\Employee\Services\Contracts\EmployeeTenurePolicyInterface;
use App\Modules\Employee\Services\EmployeeService;
use App\Modules\Employee\Services\EmployeeTenurePolicy;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

/**
 * Plugs the Employee module into the app: interface bindings, rate limit, routes and migrations.
 */
final class EmployeeServiceProvider extends ServiceProvider
{
    public const REQUESTS_PER_MINUTE = 60;

    /** @var array<class-string, class-string> */
    public array $bindings = [
        EmployeeRepositoryInterface::class => EmployeeRepository::class,
        EmployeeServiceInterface::class => EmployeeService::class,
        EmployeeTenurePolicyInterface::class => EmployeeTenurePolicy::class,
    ];

    public function boot(): void
    {
        // Counted per signed-in user (the route authenticates first): one admin calling in a loop
        // is slowed down without affecting the others, even behind the same IP.
        RateLimiter::for('employees', fn (Request $request) => Limit::perMinute(self::REQUESTS_PER_MINUTE)->by((string) $request->user()?->getAuthIdentifier()));

        $this->loadRoutesFrom(__DIR__.'/../Routes/api.php');
        $this->loadMigrationsFrom(__DIR__.'/../Database/Migrations');
    }
}
