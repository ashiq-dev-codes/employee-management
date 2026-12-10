<?php

declare(strict_types=1);

namespace App\Modules\Auth\Enums;

/**
 * What a user may do: only admins can sign in to the app; employees are HR records with a user.
 */
enum UserRole: string
{
    case Admin = 'admin';
    case Employee = 'employee';
}
