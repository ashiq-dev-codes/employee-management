<?php

declare(strict_types=1);

namespace App\Modules\Auth\Providers;

use App\Modules\Auth\Middleware\EnsureUserIsAdmin;
use App\Modules\Auth\Repositories\Contracts\UserRepositoryInterface;
use App\Modules\Auth\Repositories\UserRepository;
use App\Modules\Auth\Services\AuthService;
use App\Modules\Auth\Services\Contracts\AuthServiceInterface;
use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Http\Request;
use Illuminate\Routing\Router;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;
use Illuminate\Support\Str;

/**
 * Plugs the Auth module into the app: bindings, login rate limit, `admin` middleware, routes and migrations.
 */
final class AuthServiceProvider extends ServiceProvider
{
    public const LOGIN_ATTEMPTS_PER_MINUTE = 5;

    /** @var array<class-string, class-string> */
    public array $bindings = [
        AuthServiceInterface::class => AuthService::class,
        UserRepositoryInterface::class => UserRepository::class,
    ];

    public function boot(Router $router): void
    {
        RateLimiter::for('login', fn (Request $request) => Limit::perMinute(self::LOGIN_ATTEMPTS_PER_MINUTE)->by($this->loginKey($request)));
        $router->aliasMiddleware('admin', EnsureUserIsAdmin::class);

        $this->loadRoutesFrom(__DIR__.'/../Routes/api.php');
        $this->loadMigrationsFrom(__DIR__.'/../Database/Migrations');
    }

    // Email + IP: slows down guessing one account's password without locking its owner out from elsewhere.
    private function loginKey(Request $request): string
    {
        $email = $request->input('email');

        return (is_string($email) ? Str::lower(trim($email)) : '').'|'.$request->ip();
    }
}
