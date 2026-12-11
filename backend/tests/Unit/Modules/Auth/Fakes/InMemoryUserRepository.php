<?php

declare(strict_types=1);

namespace Tests\Unit\Modules\Auth\Fakes;

use App\Modules\Auth\Models\User;
use App\Modules\Auth\Repositories\Contracts\UserRepositoryInterface;
use DateTimeInterface;
use Laravel\Sanctum\NewAccessToken;
use Laravel\Sanctum\PersonalAccessToken;

/**
 * The user repository in an array, for service unit tests: no database, and issued and revoked tokens are recorded.
 */
final class InMemoryUserRepository implements UserRepositoryInterface
{
    /** @var list<array{name: string, expires_at: DateTimeInterface}> */
    public array $issuedTokens = [];

    public int $revokedTokens = 0;

    /** @var array<string, User> */
    private array $users = [];

    public function __construct(User ...$users)
    {
        foreach ($users as $user) {
            $this->users[$user->email] = $user;
        }
    }

    public function findByEmail(string $email): ?User
    {
        return $this->users[$email] ?? null;
    }

    public function createToken(User $user, string $name, DateTimeInterface $expiresAt): NewAccessToken
    {
        $this->issuedTokens[] = ['name' => $name, 'expires_at' => $expiresAt];

        return new NewAccessToken(new PersonalAccessToken(['name' => $name]), '1|plain-text-token');
    }

    public function revokeCurrentToken(User $user): void
    {
        $this->revokedTokens++;
    }
}
