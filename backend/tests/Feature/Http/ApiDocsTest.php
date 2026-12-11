<?php

declare(strict_types=1);

namespace Tests\Feature\Http;

use Tests\TestCase;

/**
 * The Swagger / OpenAPI docs: served in local development, closed everywhere else (spec §4).
 */
final class ApiDocsTest extends TestCase
{
    public function test_local_serves_the_openapi_file_with_every_endpoint_and_bearer_auth(): void
    {
        $this->app->detectEnvironment(fn (): string => 'local');

        $response = $this->get('/docs/api.json')->assertOk();

        $this->assertSame([
            '/auth/login',
            '/auth/me',
            '/auth/logout',
            '/employees',
            '/employees/summary',
            '/employees/{id}',
        ], array_keys($response->json('paths')));
        $this->assertSame('bearer', $response->json('components.securitySchemes.http.scheme'));
        $this->get('/docs/api')->assertOk();
    }

    public function test_other_environments_get_403(): void
    {
        $this->app->detectEnvironment(fn (): string => 'production');

        $this->get('/docs/api.json')->assertForbidden();
        $this->get('/docs/api')->assertForbidden();
    }
}
