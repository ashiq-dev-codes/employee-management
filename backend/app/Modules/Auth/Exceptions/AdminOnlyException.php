<?php

declare(strict_types=1);

namespace App\Modules\Auth\Exceptions;

use Symfony\Component\HttpKernel\Exception\AccessDeniedHttpException;

/**
 * A signed-in or correctly identified user who is not an admin: a 403 the API's exception renderer turns into the envelope.
 */
final class AdminOnlyException extends AccessDeniedHttpException
{
    public function __construct()
    {
        parent::__construct('Only admins can use this app.');
    }
}
