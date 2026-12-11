<?php

use App\Modules\Employee\Controllers\EmployeeController;
use Illuminate\Support\Facades\Route;

// Loaded by EmployeeServiceProvider with loadRoutesFrom(), so the full `api/...` prefix is written here.
// Admins only (`auth:sanctum` + `admin` from the Auth module); `throttle:employees` is the limit the provider defines.
Route::prefix('api/employees')
    ->middleware(['api', 'auth:sanctum', 'admin', 'throttle:employees'])
    ->group(function () {
        Route::get('/', [EmployeeController::class, 'index']);
        Route::post('/', [EmployeeController::class, 'store']);
        Route::get('/summary', [EmployeeController::class, 'summary']);
        Route::get('/{id}', [EmployeeController::class, 'show'])->whereNumber('id');
        Route::put('/{id}', [EmployeeController::class, 'update'])->whereNumber('id');
        Route::delete('/{id}', [EmployeeController::class, 'destroy'])->whereNumber('id');
    });
