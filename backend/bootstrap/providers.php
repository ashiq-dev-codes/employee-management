<?php

use App\Modules\Auth\Providers\AuthServiceProvider;
use App\Modules\Employee\Providers\EmployeeServiceProvider;
use App\Providers\ApiDocsServiceProvider;

// One service provider per module, plus the API docs.
return [
    AuthServiceProvider::class,
    EmployeeServiceProvider::class,
    ApiDocsServiceProvider::class,
];
