<?php

declare(strict_types=1);

namespace App\Modules\Auth\Controllers;

use App\Http\Responses\ApiResponse;
use App\Modules\Auth\Requests\LoginRequest;
use App\Modules\Auth\Resources\AuthTokenResource;
use App\Modules\Auth\Resources\UserResource;
use App\Modules\Auth\Services\Contracts\AuthServiceInterface;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Sign-in endpoints. Thin: calls the service and wraps the resource in the API envelope.
 */
final class AuthController
{
    public function __construct(private readonly AuthServiceInterface $service) {}

    /**
     * Sign in
     *
     * Admins only; 5 attempts a minute per email + IP.
     *
     * @unauthenticated
     */
    public function login(LoginRequest $request): JsonResponse
    {
        return ApiResponse::success(
            new AuthTokenResource($this->service->login(
                $request->validated('email'),
                $request->validated('password'),
            )),
            'Signed in successfully.',
        );
    }

    /** The signed-in admin */
    public function me(Request $request): JsonResponse
    {
        return ApiResponse::success(new UserResource($request->user()), 'User retrieved successfully.');
    }

    /** Sign out (revokes this token) */
    public function logout(Request $request): JsonResponse
    {
        $this->service->logout($request->user());

        return ApiResponse::success(null, 'Signed out successfully.');
    }
}
