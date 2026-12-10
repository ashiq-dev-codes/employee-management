<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Modules\Auth\Database\Seeders\AdminSeeder;
use App\Modules\Employee\Database\Seeders\EmployeeSeeder;
use Illuminate\Database\Seeder;

/**
 * Runs each module's seeder. `php artisan db:seed` starts here.
 */
final class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call([AdminSeeder::class, EmployeeSeeder::class]);
    }
}
