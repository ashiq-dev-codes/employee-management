<?php

declare(strict_types=1);

namespace App\Modules\Employee\Exceptions;

use Exception;
use Illuminate\Http\JsonResponse;

/**
 * No employee has the requested id. Laravel calls render() and returns a 404.
 */
final class EmployeeNotFoundException extends Exception
{
    public function __construct()
    {
        parent::__construct('Employee not found.', 404);
    }

    public function render(): JsonResponse
    {
        return response()->json(['message' => $this->getMessage()], 404);
    }
}
