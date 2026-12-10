<?php

declare(strict_types=1);

namespace App\Modules\Auth\Services\Contracts;

use App\Modules\Auth\Exceptions\AdminOnlyException;
use App\Modules\Auth\Models\User;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\NewAccessToken;

interface AuthServiceInterface
{
    /**
     * Checks the credentials and the role, then issues a token that expires after the configured time.
     *
     * @throws ValidationException unknown email, wrong password or a user with no password
     * @throws AdminOnlyException right password, but not an admin
     */
    public function login(string $email, string $password, ?string $deviceName): NewAccessToken;

    public function logout(User $user): void;
}
