<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Auth;

use App\Modules\Auth\Database\Factories\UserFactory;
use App\Modules\Auth\Models\User;
use App\Modules\Auth\Providers\AuthServiceProvider;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Testing\TestResponse;
use Tests\TestCase;

/**
 * POST /api/auth/login, GET /api/auth/me and POST /api/auth/logout end to end with real Sanctum tokens (spec §4).
 */
final class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    private const INVALID_CREDENTIALS = [
        'status' => false,
        'message' => 'These credentials do not match our records.',
        'data' => null,
        'errors' => ['email' => ['These credentials do not match our records.']],
    ];

    private const UNAUTHENTICATED = ['status' => false, 'message' => 'Unauthenticated.', 'data' => null];

    private User $admin;

    protected function setUp(): void
    {
        parent::setUp();
        $this->travelTo('2026-12-10 10:00:00');
        $this->admin = User::factory()->admin()->create(['name' => 'Admin', 'email' => 'admin@example.com']);
    }

    public function test_login_returns_a_token_its_expiry_and_the_user(): void
    {
        $response = $this->login('admin@example.com', UserFactory::ADMIN_PASSWORD, ['device_name' => 'Chrome']);

        $response->assertOk()
            ->assertExactJsonStructure(['status', 'message', 'data' => ['token', 'token_type', 'expires_at', 'user']])
            ->assertJson([
                'status' => true,
                'message' => 'Signed in successfully.',
                'data' => [
                    'token_type' => 'Bearer',
                    'expires_at' => '2026-12-17T10:00:00+00:00',
                    'user' => ['id' => $this->admin->id, 'name' => 'Admin', 'email' => 'admin@example.com', 'role' => 'admin'],
                ],
            ]);
        $this->assertExactUserKeys($response->json('data.user'));
        $this->assertDatabaseHas('personal_access_tokens', ['tokenable_id' => $this->admin->id, 'name' => 'Chrome']);
        $this->withToken($response->json('data.token'))->getJson('/api/auth/me')->assertOk();
    }

    public function test_login_trims_and_lower_cases_the_email_and_names_the_token_app_by_default(): void
    {
        $this->login('  ADMIN@Example.com ', UserFactory::ADMIN_PASSWORD)->assertOk();

        $this->assertDatabaseHas('personal_access_tokens', ['tokenable_id' => $this->admin->id, 'name' => 'app']);
    }

    public function test_unknown_email_and_wrong_password_get_the_same_422(): void
    {
        $unknownEmail = $this->login('nobody@example.com', UserFactory::ADMIN_PASSWORD);
        $wrongPassword = $this->login('admin@example.com', 'wrong-password');

        $unknownEmail->assertUnprocessable()->assertExactJson(self::INVALID_CREDENTIALS);
        $wrongPassword->assertUnprocessable()->assertExactJson(self::INVALID_CREDENTIALS);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_a_user_without_a_password_cannot_sign_in(): void
    {
        User::factory()->create(['email' => 'asha.rao@example.com']);

        $this->login('asha.rao@example.com', '')->assertUnprocessable();
        $this->login('asha.rao@example.com', 'anything')->assertUnprocessable()->assertExactJson(self::INVALID_CREDENTIALS);
    }

    public function test_an_employee_with_the_right_password_gets_403(): void
    {
        User::factory()->create(['email' => 'asha.rao@example.com', 'password' => 'secret-password']);

        $this->login('asha.rao@example.com', 'secret-password')
            ->assertForbidden()
            ->assertExactJson(['status' => false, 'message' => 'Only admins can use this app.', 'data' => null]);
        $this->assertDatabaseCount('personal_access_tokens', 0);
    }

    public function test_missing_or_malformed_fields_get_field_errors(): void
    {
        $this->postJson('/api/auth/login', [])
            ->assertUnprocessable()
            ->assertJsonPath('errors.email', ['Enter an email address.'])
            ->assertJsonPath('errors.password', ['Enter your password.']);

        $this->login('not-an-email', 'x')
            ->assertUnprocessable()
            ->assertJsonPath('errors.email', ['Enter a valid email address.']);

        $this->login('admin@example.com', UserFactory::ADMIN_PASSWORD, ['device_name' => str_repeat('a', 101)])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_name');
    }

    public function test_attempt_6_in_a_minute_for_one_email_gets_429(): void
    {
        for ($i = 0; $i < AuthServiceProvider::LOGIN_ATTEMPTS_PER_MINUTE; $i++) {
            $this->login('admin@example.com', 'wrong-password')->assertUnprocessable();
        }

        $this->login('admin@example.com', UserFactory::ADMIN_PASSWORD)
            ->assertTooManyRequests()
            ->assertExactJson(['status' => false, 'message' => 'Too Many Attempts.', 'data' => null])
            ->assertHeader('Retry-After');

        // Counted per email + IP: another account from the same IP can still try.
        $this->login('someone.else@example.com', 'wrong-password')->assertUnprocessable();

        $this->travel(61)->seconds();
        $this->login('admin@example.com', UserFactory::ADMIN_PASSWORD)->assertOk();
    }

    public function test_me_returns_the_signed_in_user(): void
    {
        $this->withToken($this->tokenFor($this->admin))
            ->getJson('/api/auth/me')
            ->assertOk()
            ->assertExactJson([
                'status' => true,
                'message' => 'User retrieved successfully.',
                'data' => ['id' => $this->admin->id, 'name' => 'Admin', 'email' => 'admin@example.com', 'role' => 'admin'],
            ]);
    }

    public function test_logout_revokes_the_token_used_for_the_request(): void
    {
        $token = $this->tokenFor($this->admin);
        $otherDevice = $this->tokenFor($this->admin);

        $this->withToken($token)
            ->postJson('/api/auth/logout')
            ->assertOk()
            ->assertExactJson(['status' => true, 'message' => 'Signed out successfully.', 'data' => null]);

        $this->forgetSignedInUser();
        $this->withToken($token)->getJson('/api/auth/me')->assertUnauthorized()->assertExactJson(self::UNAUTHENTICATED);
        $this->forgetSignedInUser();
        $this->withToken($otherDevice)->getJson('/api/auth/me')->assertOk();
    }

    public function test_no_token_or_an_unknown_token_gets_401(): void
    {
        $this->getJson('/api/auth/me')->assertUnauthorized()->assertExactJson(self::UNAUTHENTICATED);
        $this->postJson('/api/auth/logout')->assertUnauthorized()->assertExactJson(self::UNAUTHENTICATED);
        $this->withToken('1|not-a-real-token')->getJson('/api/auth/me')->assertUnauthorized()->assertExactJson(self::UNAUTHENTICATED);
    }

    public function test_a_token_works_for_7_days_then_gets_401(): void
    {
        $token = $this->tokenFor($this->admin);

        $this->travelTo('2026-12-17 09:59:00');
        $this->withToken($token)->getJson('/api/auth/me')->assertOk();

        $this->forgetSignedInUser();
        $this->travelTo('2026-12-17 10:00:01');
        $this->withToken($token)->getJson('/api/auth/me')->assertUnauthorized()->assertExactJson(self::UNAUTHENTICATED);
    }

    public function test_an_employee_token_gets_403_on_me_and_logout(): void
    {
        $this->actingAsEmployeeUser();

        $this->getJson('/api/auth/me')->assertForbidden()->assertJsonPath('message', 'Only admins can use this app.');
        $this->postJson('/api/auth/logout')->assertForbidden();
    }

    /** @param  array<string, mixed>  $extra */
    private function login(string $email, string $password, array $extra = []): TestResponse
    {
        return $this->postJson('/api/auth/login', ['email' => $email, 'password' => $password, ...$extra]);
    }

    private function tokenFor(User $user): string
    {
        $token = $this->login($user->email, UserFactory::ADMIN_PASSWORD)->assertOk()->json('data.token');
        $this->forgetSignedInUser();

        return $token;
    }

    // The test app keeps the resolved guard between requests; a real client gets a fresh one each time.
    private function forgetSignedInUser(): void
    {
        $this->app['auth']->forgetGuards();
    }

    /** @param  array<string, mixed>  $user */
    private function assertExactUserKeys(array $user): void
    {
        $this->assertSame(['id', 'name', 'email', 'role'], array_keys($user));
    }
}
