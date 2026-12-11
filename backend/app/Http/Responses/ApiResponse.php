<?php

declare(strict_types=1);

namespace App\Http\Responses;

use Illuminate\Auth\AuthenticationException;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Exception\HttpExceptionInterface;
use Throwable;

/**
 * The one JSON envelope every API response uses: {"status", "message", "data"}.
 */
final class ApiResponse
{
    public static function success(mixed $data, string $message, int $status = Response::HTTP_OK): JsonResponse
    {
        return self::make(true, $message, $data, $status);
    }

    /**
     * One page of a list: `data` stays the list of $items, and `meta` says where the page sits.
     */
    public static function paginated(LengthAwarePaginator $page, JsonResource $items, string $message): JsonResponse
    {
        return self::make(true, $message, $items, Response::HTTP_OK, ['meta' => [
            'current_page' => $page->currentPage(),
            'per_page' => $page->perPage(),
            'total' => $page->total(),
            'last_page' => $page->lastPage(),
        ]]);
    }

    /**
     * @param  array<string, list<string>>|null  $errors  Field errors of a 422.
     * @param  array<string, string>  $headers
     */
    public static function error(string $message, int $status, ?array $errors = null, array $headers = []): JsonResponse
    {
        $extra = $errors === null ? [] : ['errors' => $errors];

        return self::make(false, $message, null, $status, $extra, $headers);
    }

    /**
     * Any exception thrown while handling an API request, as an error envelope.
     */
    public static function fromThrowable(Throwable $e): JsonResponse
    {
        return match (true) {
            $e instanceof ValidationException => self::error($e->getMessage(), $e->status, $e->errors()),
            $e instanceof AuthenticationException => self::error('Unauthenticated.', Response::HTTP_UNAUTHORIZED),
            $e instanceof HttpExceptionInterface => self::error(self::httpMessage($e), $e->getStatusCode(), headers: $e->getHeaders()),
            default => self::error(self::serverMessage($e), Response::HTTP_INTERNAL_SERVER_ERROR),
        };
    }

    /**
     * @param  array<string, mixed>  $extra
     * @param  array<string, string>  $headers
     */
    private static function make(bool $status, string $message, mixed $data, int $code, array $extra = [], array $headers = []): JsonResponse
    {
        return new JsonResponse(['status' => $status, 'message' => $message, 'data' => $data, ...$extra], $code, $headers);
    }

    // Laravel's "No query results for model [App\...]" names internal classes, so it never reaches the client.
    private static function httpMessage(HttpExceptionInterface $e): string
    {
        $message = $e->getPrevious() instanceof ModelNotFoundException ? '' : $e->getMessage();

        return $message !== '' ? $message : (Response::$statusTexts[$e->getStatusCode()] ?? 'Error').'.';
    }

    private static function serverMessage(Throwable $e): string
    {
        return config('app.debug') ? $e->getMessage() : 'Something went wrong on our side. Please try again.';
    }
}
