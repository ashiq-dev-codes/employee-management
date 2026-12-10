<?php

use App\Modules\Auth\Models\User;

// API-only: requests sign in with a Sanctum bearer token; there is no session guard or password reset.
return [

    'defaults' => [
        'guard' => 'sanctum',
    ],

    'guards' => [
        'sanctum' => [
            'driver' => 'sanctum',
            'provider' => 'users',
        ],
    ],

    'providers' => [
        'users' => [
            'driver' => 'eloquent',
            'model' => User::class,
        ],
    ],

];
