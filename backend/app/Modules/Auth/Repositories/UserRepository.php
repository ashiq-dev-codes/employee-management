<?php

declare(strict_types=1);

namespace App\Modules\Auth\Repositories;

use App\Modules\Auth\Models\User;
use App\Modules\Auth\Repositories\Contracts\UserRepositoryInterface;
use DateTimeInterface;
use Laravel\Sanctum\NewAccessToken;

/**
 * Database access for users and their Sanctum tokens. No business logic.
 */
final class UserRepository implements UserRepositoryInterface
{
    public function __construct(private readonly User $model) {}

    public function findByEmail(string $email): ?User
    {
        return $this->model->newQuery()->where('email', $email)->first();
    }

    public function createToken(User $user, string $name, DateTimeInterface $expiresAt): NewAccessToken
    {
        return $user->createToken($name, ['*'], $expiresAt);
    }

    public function revokeCurrentToken(User $user): void
    {
        $user->currentAccessToken()->delete();
    }
}
