<?php

declare(strict_types=1);

namespace App\Modules\Employee\Controllers;

use App\Modules\Employee\Resources\EmployeeResource;
use App\Modules\Employee\Services\Contracts\EmployeeServiceInterface;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

/**
 * Employee endpoints. Thin: calls the service and returns a resource.
 */
final class EmployeeController
{
    public function __construct(private readonly EmployeeServiceInterface $service) {}

    public function index(): AnonymousResourceCollection
    {
        return EmployeeResource::collection($this->service->getAll());
    }

    public function show(int $id): EmployeeResource
    {
        return new EmployeeResource($this->service->getById($id));
    }
}
