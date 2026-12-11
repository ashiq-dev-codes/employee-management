<?php

declare(strict_types=1);

namespace App\Modules\Employee\Controllers;

use App\Http\Responses\ApiResponse;
use App\Modules\Employee\Requests\ListEmployeesRequest;
use App\Modules\Employee\Requests\StoreEmployeeRequest;
use App\Modules\Employee\Requests\UpdateEmployeeRequest;
use App\Modules\Employee\Resources\EmployeeResource;
use App\Modules\Employee\Resources\EmployeeSummaryResource;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use Illuminate\Http\JsonResponse;
use Symfony\Component\HttpFoundation\Response;

/**
 * Employee endpoints. Thin: calls the service and wraps the resource in the API envelope.
 */
final class EmployeeController
{
    public function __construct(private readonly EmployeeServiceInterface $service) {}

    /**
     * List employees (paged)
     *
     * Search, filter and sort cover everyone; `meta` says where the page sits.
     */
    public function index(ListEmployeesRequest $request): JsonResponse
    {
        $page = $this->service->paginate($request->toQuery());

        return ApiResponse::paginated($page, EmployeeResource::collection($page->items()), 'Employees retrieved successfully.');
    }

    /** Team summary (dashboard counts, departments, top five lists) */
    public function summary(): JsonResponse
    {
        return ApiResponse::success(
            new EmployeeSummaryResource($this->service->summary()),
            'Summary retrieved successfully.',
        );
    }

    /** One employee */
    public function show(int $id): JsonResponse
    {
        return ApiResponse::success(
            new EmployeeResource($this->service->getById($id)),
            'Employee retrieved successfully.',
        );
    }

    /** Add an employee (and its user) */
    public function store(StoreEmployeeRequest $request): JsonResponse
    {
        return ApiResponse::success(
            new EmployeeResource($this->service->create($request->toData())),
            'Employee added successfully.',
            Response::HTTP_CREATED,
        );
    }

    /** Edit an employee */
    public function update(UpdateEmployeeRequest $request, int $id): JsonResponse
    {
        return ApiResponse::success(
            new EmployeeResource($this->service->update($id, $request->toData())),
            'Employee updated successfully.',
        );
    }

    /** Delete an employee (and its user) */
    public function destroy(int $id): JsonResponse
    {
        $this->service->delete($id);

        return ApiResponse::success(null, 'Employee deleted successfully.');
    }
}
