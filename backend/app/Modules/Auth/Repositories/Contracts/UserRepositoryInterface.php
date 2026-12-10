<?php

declare(strict_types=1);

namespace App\Modules\Auth\Repositories\Contracts;

use App\Modules\Auth\Models\User;
use DateTimeInterface;
use Laravel\Sanctum\NewAccessToken;

interface UserRepositoryInterface
{
    public function findByEmail(string $email): ?User;

    public function createToken(User $user, string $name, DateTimeInterface $expiresAt): NewAccessToken;

    /** Deletes the token the current request was authenticated with. */
    public function revokeCurrentToken(User $user): void;
}
