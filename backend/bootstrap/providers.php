<?php

use App\Modules\Auth\Providers\AuthServiceProvider;
use App\Modules\Employee\Providers\EmployeeServiceProvider;

// One service provider per module.
return [
    AuthServiceProvider::class,
    EmployeeServiceProvider::class,
];
