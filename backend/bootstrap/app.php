<?php

use App\Http\Responses\ApiResponse;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Exceptions\HttpResponseException;
use Illuminate\Http\Request;

// API-only app: routes come from each module's service provider.
return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(health: '/up')
    ->withMiddleware(function (Middleware $middleware): void {
        // No login page to send guests to: an API guest gets the 401 envelope instead of a redirect.
        $middleware->redirectGuestsTo(fn () => null);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Every API error, ours or Laravel's (401, 403, 404, 405, 422, 429, 500), leaves in the same envelope.
        $exceptions->render(function (Throwable $e, Request $request) {
            // An HttpResponseException already carries the response it wants to send.
            if (! $request->is('api/*') || $e instanceof HttpResponseException) {
                return null;
            }

            return ApiResponse::fromThrowable($e);
        });
    })->create();
