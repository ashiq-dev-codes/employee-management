<?php

declare(strict_types=1);

namespace App\Modules\Employee\Providers;

use App\Modules\Employee\Repositories\Contracts\EmployeeRepositoryInterface;
use App\Modules\Employee\Repositories\EmployeeRepository;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use App\Modules\Employee\Services\Contracts\EmployeeTenurePolicyInterface;
use App\Modules\Employee\Services\EmployeeService;
use App\Modules\Employee\Services\EmployeeTenurePolicy;
use Illuminate\Support\ServiceProvider;

/**
 * Plugs the Employee module into the app: interface bindings, routes and migrations.
 */
final class EmployeeServiceProvider extends ServiceProvider
{
    /** @var array<class-string, class-string> */
    public array $bindings = [
        EmployeeRepositoryInterface::class => EmployeeRepository::class,
        EmployeeServiceInterface::class => EmployeeService::class,
        EmployeeTenurePolicyInterface::class => EmployeeTenurePolicy::class,
    ];

    public function boot(): void
    {
        $this->loadRoutesFrom(__DIR__.'/../Routes/api.php');
        $this->loadMigrationsFrom(__DIR__.'/../Database/Migrations');
    }
}
