<?php

declare(strict_types=1);

namespace App\Modules\Auth\Middleware;

use App\Modules\Auth\Enums\UserRole;
use App\Modules\Auth\Exceptions\AdminOnlyException;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Route middleware `admin`: lets only admins through; runs after `auth:sanctum`.
 */
final class EnsureUserIsAdmin
{
    /** @param  Closure(Request): Response  $next */
    public function handle(Request $request, Closure $next): Response
    {
        if ($request->user()?->role !== UserRole::Admin) {
            throw new AdminOnlyException;
        }

        return $next($request);
    }
}
