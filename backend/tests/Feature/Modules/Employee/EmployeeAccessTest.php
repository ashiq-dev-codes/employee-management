<?php

declare(strict_types=1);

namespace Tests\Feature\Modules\Employee;

use App\Modules\Employee\Models\Employee;
use Illuminate\Foundation\Testing\RefreshDatabase;
use PHPUnit\Framework\Attributes\DataProvider;
use Tests\TestCase;

/**
 * Every employee endpoint is for admins only: 401 without a token, 403 with an employee's token (spec §4).
 */
final class EmployeeAccessTest extends TestCase
{
    use RefreshDatabase;

    /** @return array<string, array{string, bool}> method, needs an id */
    public static function endpoints(): array
    {
        return [
            'list' => ['GET', false],
            'show' => ['GET', true],
            'create' => ['POST', false],
            'update' => ['PUT', true],
            'delete' => ['DELETE', true],
        ];
    }

    #[DataProvider('endpoints')]
    public function test_requests_without_a_token_get_401(string $method, bool $needsId): void
    {
        $this->json($method, $this->uri($needsId))
            ->assertUnauthorized()
            ->assertExactJson(['status' => false, 'message' => 'Unauthenticated.', 'data' => null]);
    }

    #[DataProvider('endpoints')]
    public function test_requests_with_an_employee_token_get_403(string $method, bool $needsId): void
    {
        $this->actingAsEmployeeUser();

        $this->json($method, $this->uri($needsId))
            ->assertForbidden()
            ->assertExactJson(['status' => false, 'message' => 'Only admins can use this app.', 'data' => null]);
    }

    public function test_a_request_without_accept_json_gets_the_401_envelope_not_a_redirect(): void
    {
        $this->get('/api/employees')
            ->assertUnauthorized()
            ->assertExactJson(['status' => false, 'message' => 'Unauthenticated.', 'data' => null]);
    }

    private function uri(bool $needsId): string
    {
        return $needsId ? '/api/employees/'.Employee::factory()->create()->id : '/api/employees';
    }
}
