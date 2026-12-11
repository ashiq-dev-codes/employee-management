<?php

declare(strict_types=1);

namespace App\Modules\Employee\Resources;

use App\Modules\Employee\DTO\EmployeeSummaryDTO;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * The summary JSON shape of spec §4.
 *
 * @property EmployeeSummaryDTO $resource
 */
final class EmployeeSummaryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $summary = $this->resource;

        return [
            'total' => $summary->total,
            'active' => $summary->active,
            'inactive' => $summary->inactive(),
            'long_service' => $summary->longService,
            'departments' => array_map(fn (array $department): array => [
                'name' => $department['name'],
                'total' => $department['total'],
                'long_service' => $department['longService'],
            ], $summary->departments),
            'long_service_employees' => EmployeeResource::collection($summary->longServiceEmployees),
            'recent_joiners' => EmployeeResource::collection($summary->recentJoiners),
        ];
    }
}
