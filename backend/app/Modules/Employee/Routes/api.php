<?php

use App\Modules\Employee\Controllers\EmployeeController;
use Illuminate\Support\Facades\Route;

// Loaded by EmployeeServiceProvider with loadRoutesFrom(), so the full `api/...` prefix is written here.
// `throttle:employees` applies the rate limit the provider defines under that name.
Route::prefix('api/employees')
    ->middleware(['api', 'throttle:employees'])
    ->group(function () {
        Route::get('/', [EmployeeController::class, 'index']);
        Route::get('/{id}', [EmployeeController::class, 'show'])->whereNumber('id');
    });
