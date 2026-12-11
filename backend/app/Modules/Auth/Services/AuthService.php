<?php

declare(strict_types=1);

namespace App\Modules\Auth\Services;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Exceptions\AdminOnlyException;
use App\Modules\Auth\Models\User;
use App\Modules\Auth\Repositories\Contracts\UserRepositoryInterface;
use App\Modules\Auth\Services\Contracts\AuthServiceInterface;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\NewAccessToken;

/**
 * Sign-in logic: checks credentials and role, issues and revokes Sanctum tokens.
 */
final class AuthService implements AuthServiceInterface
{
    private const INVALID_CREDENTIALS = 'These credentials do not match our records.';

    // Sanctum stores a name with every token; this app has one kind of token.
    private const TOKEN_NAME = 'app';

    // A bcrypt hash of a random string nobody knows: checked when there is no real hash to check.
    private const DUMMY_HASH = '$2y$12$F1.c4DwtDgPKKVf9C7wdw.HAPiSlw6s4FpuH7Mc.Zo0ORXajq.L9C';

    public function __construct(private readonly UserRepositoryInterface $users) {}

    public function login(string $email, string $password): NewAccessToken
    {
        $user = $this->users->findByEmail($email);

        if (! $this->passwordMatches($user, $password)) {
            throw ValidationException::withMessages(['email' => self::INVALID_CREDENTIALS]);
        }

        if ($user->role !== UserRole::Admin) {
            throw new AdminOnlyException;
        }

        return $this->users->createToken($user, self::TOKEN_NAME, $this->tokenExpiry());
    }

    public function logout(User $user): void
    {
        $this->users->revokeCurrentToken($user);
    }

    // Always runs one hash check, even for an unknown email or a user with no password,
    // so the response time doesn't reveal which emails exist.
    private function passwordMatches(?User $user, string $password): bool
    {
        $matches = Hash::check($password, $user?->password ?? self::DUMMY_HASH);

        return $matches && $user?->password !== null;
    }

    private function tokenExpiry(): CarbonImmutable
    {
        return CarbonImmutable::now()->addMinutes((int) config('sanctum.expiration'));
    }
}
