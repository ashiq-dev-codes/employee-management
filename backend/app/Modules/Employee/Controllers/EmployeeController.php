<?php

declare(strict_types=1);

namespace App\Modules\Employee\Controllers;

use App\Http\Responses\ApiResponse;
use App\Modules\Employee\Resources\EmployeeResource;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use Illuminate\Http\JsonResponse;

/**
 * Employee endpoints. Thin: calls the service and wraps the resource in the API envelope.
 */
final class EmployeeController
{
    public function __construct(private readonly EmployeeServiceInterface $service) {}

    public function index(): JsonResponse
    {
        return ApiResponse::success(
            EmployeeResource::collection($this->service->getAll()),
            'Employees retrieved successfully.',
        );
    }

    public function show(int $id): JsonResponse
    {
        return ApiResponse::success(
            new EmployeeResource($this->service->getById($id)),
            'Employee retrieved successfully.',
        );
    }
}
