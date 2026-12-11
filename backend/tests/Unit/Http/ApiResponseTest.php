<?php

declare(strict_types=1);

namespace Tests\Unit\Http;

use App\Http\Responses\ApiResponse;
use App\Modules\Auth\Exceptions\AdminOnlyException;
use App\Modules\Employee\Exceptions\EmployeeNotFoundException;
use Illuminate\Auth\AuthenticationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\Exceptions\ThrottleRequestsException;
use Illuminate\Http\JsonResponse;
use Illuminate\Validation\ValidationException;
use RuntimeException;
use Symfony\Component\HttpKernel\Exception\MethodNotAllowedHttpException;
use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;
use Tests\TestCase;

/**
 * The one envelope, and how each kind of error becomes it. No HTTP request: the responses are built directly.
 */
final class ApiResponseTest extends TestCase
{
    public function test_success_wraps_the_data(): void
    {
        $response = ApiResponse::success(['id' => 1], 'Employee created successfully.', 201);

        $this->assertSame(201, $response->getStatusCode());
        $this->assertSame(
            ['status' => true, 'message' => 'Employee created successfully.', 'data' => ['id' => 1]],
            $response->getData(true),
        );
    }

    public function test_a_validation_error_is_a_422_with_field_errors(): void
    {
        $response = ApiResponse::fromThrowable(
            ValidationException::withMessages(['email' => 'This email is already in use.']),
        );

        $this->assertSame(422, $response->getStatusCode());
        $this->assertSame([
            'status' => false,
            'message' => 'This email is already in use.',
            'data' => null,
            'errors' => ['email' => ['This email is already in use.']],
        ], $response->getData(true));
    }

    public function test_no_or_a_bad_token_is_a_401(): void
    {
        $this->assertEnvelope(ApiResponse::fromThrowable(new AuthenticationException), 401, 'Unauthenticated.');
    }

    public function test_a_module_exception_keeps_its_status_and_message(): void
    {
        $this->assertEnvelope(ApiResponse::fromThrowable(new AdminOnlyException), 403, 'Only admins can use this app.');
        $this->assertEnvelope(ApiResponse::fromThrowable(new EmployeeNotFoundException), 404, 'Employee not found.');
    }

    public function test_an_http_error_without_a_message_uses_the_status_text(): void
    {
        $this->assertEnvelope(ApiResponse::fromThrowable(new NotFoundHttpException), 404, 'Not Found.');
    }

    public function test_laravels_model_not_found_message_never_reaches_the_client(): void
    {
        $e = new NotFoundHttpException('No query results for model [App\Modules\Employee\Models\Employee] 9', new ModelNotFoundException);

        $this->assertEnvelope(ApiResponse::fromThrowable($e), 404, 'Not Found.');
    }

    public function test_headers_such_as_retry_after_and_allow_are_kept(): void
    {
        $tooMany = ApiResponse::fromThrowable(new ThrottleRequestsException('Too Many Attempts.', headers: ['Retry-After' => '42']));
        $wrongMethod = ApiResponse::fromThrowable(new MethodNotAllowedHttpException(['GET', 'HEAD']));

        $this->assertSame(429, $tooMany->getStatusCode());
        $this->assertSame('42', $tooMany->headers->get('Retry-After'));
        $this->assertSame(405, $wrongMethod->getStatusCode());
        $this->assertSame('GET, HEAD', $wrongMethod->headers->get('Allow'));
    }

    public function test_an_unexpected_error_hides_its_details(): void
    {
        config(['app.debug' => false]);

        $response = ApiResponse::fromThrowable(new RuntimeException('SQLSTATE[HY000]: secret table name'));

        $this->assertEnvelope($response, 500, 'Something went wrong on our side. Please try again.');
    }

    public function test_debug_mode_shows_the_real_message_to_the_developer(): void
    {
        config(['app.debug' => true]);

        $response = ApiResponse::fromThrowable(new RuntimeException('Division by zero'));

        $this->assertEnvelope($response, 500, 'Division by zero');
    }

    private function assertEnvelope(JsonResponse $response, int $status, string $message): void
    {
        $this->assertSame($status, $response->getStatusCode());
        $this->assertSame(['status' => false, 'message' => $message, 'data' => null], $response->getData(true));
    }
}
