<?php

declare(strict_types=1);

namespace App\Modules\Employee\Exceptions;

use Symfony\Component\HttpKernel\Exception\NotFoundHttpException;

/**
 * No employee has the requested id: a 404 that the API's exception renderer turns into the error envelope.
 */
final class EmployeeNotFoundException extends NotFoundHttpException
{
    public function __construct()
    {
        parent::__construct('Employee not found.');
    }
}
