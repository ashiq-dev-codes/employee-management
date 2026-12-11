<?php

declare(strict_types=1);

namespace Tests\Unit\Modules\Auth;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Exceptions\AdminOnlyException;
use App\Modules\Auth\Models\User;
use App\Modules\Auth\Services\AuthService;
use Carbon\CarbonImmutable;
use Illuminate\Validation\ValidationException;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;
use Tests\Unit\Modules\Auth\Fakes\InMemoryUserRepository;

/**
 * The sign-in rules on their own: who gets a token, who is refused and how. No database: users live in memory.
 */
final class AuthServiceTest extends TestCase
{
    private InMemoryUserRepository $users;

    private AuthService $service;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo(CarbonImmutable::parse('2026-12-11 10:00'));

        $this->users = new InMemoryUserRepository(
            new User(['email' => 'admin@example.com', 'password' => 'secret-pass', 'role' => UserRole::Admin]),
            new User(['email' => 'asha@example.com', 'password' => 'secret-pass', 'role' => UserRole::Employee]),
            new User(['email' => 'arjun@example.com', 'password' => null, 'role' => UserRole::Employee]),
        );
        $this->service = new AuthService($this->users);
    }

    /** @return array<string, array{string, string}> email, password */
    public static function badCredentials(): array
    {
        return [
            'unknown email' => ['nobody@example.com', 'secret-pass'],
            'wrong password' => ['admin@example.com', 'wrong-pass'],
            'user with no password' => ['arjun@example.com', ''],
        ];
    }

    #[DataProvider('badCredentials')]
    public function test_bad_credentials_all_get_the_same_answer(string $email, string $password): void
    {
        try {
            $this->service->login($email, $password, null);
            $this->fail('Expected a ValidationException.');
        } catch (ValidationException $e) {
            // The same field and wording every time, so the answer never reveals which emails exist.
            $this->assertSame(['email' => ['These credentials do not match our records.']], $e->errors());
        }

        $this->assertSame([], $this->users->issuedTokens);
    }

    public function test_an_employee_with_the_right_password_is_refused(): void
    {
        $this->expectException(AdminOnlyException::class);
        $this->expectExceptionMessage('Only admins can use this app.');

        try {
            $this->service->login('asha@example.com', 'secret-pass', null);
        } finally {
            $this->assertSame([], $this->users->issuedTokens);
        }
    }

    public function test_an_admin_gets_a_token_that_expires_after_the_configured_time(): void
    {
        config(['sanctum.expiration' => 60]);

        $token = $this->service->login('admin@example.com', 'secret-pass', null);

        $this->assertSame('1|plain-text-token', $token->plainTextToken);
        $this->assertCount(1, $this->users->issuedTokens);
        $this->assertSame('app', $this->users->issuedTokens[0]['name']);
        $this->assertEquals(CarbonImmutable::parse('2026-12-11 11:00'), $this->users->issuedTokens[0]['expires_at']);
    }

    public function test_the_token_is_named_after_the_device(): void
    {
        $this->service->login('admin@example.com', 'secret-pass', 'Chrome');

        $this->assertSame('Chrome', $this->users->issuedTokens[0]['name']);
    }

    public function test_logout_revokes_the_current_token(): void
    {
        $this->service->logout(new User);

        $this->assertSame(1, $this->users->revokedTokens);
    }
}
