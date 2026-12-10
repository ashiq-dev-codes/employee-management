# Backend — agent notes

The Laravel API for Employee Management. Read [../AGENTS.md](../AGENTS.md) first (principles, git rules); this file adds backend conventions.

## Architecture: self-contained modules

The backend uses the **module pattern I worked with at MVP on the epic_api backend** (InstructorBooking module): Controllers → Services → Repositories, interfaces in `Contracts/`, DTOs, Resources, and a service provider per module. It keeps that shape but fixes what made it hard to work with:

| epic_api habit | Here |
| --- | --- |
| Module code spread across `app/Exceptions`, `app/Helpers`, `app/Models`, `database/` | **Everything a feature owns lives in its module**, including migrations, factory, seeder and exceptions. Delete the folder and the feature is gone. |
| Global helper functions (`successResponse()` …) | The same `status` / `message` / `data` envelope, from **one class**, `App\Http\Responses\ApiResponse`. No global functions, nothing to autoload. |
| try/catch + `ErrorHandler` in every controller method | **One exception renderer** (`bootstrap/app.php`) turns every API error, ours or Laravel's, into the envelope. Controllers have no try/catch and stay one statement per action. |
| Skeleton leftovers nobody uses | Removed: no `User` model, no web routes or Blade views, no Vite/npm, no empty base controller or provider. API-only. |

Request flow, one direction only:

```text
Route → Controller → Service ──→ Repository → Model (DB)
                        └──→ TenurePolicy (the 5-year rule)
Controller ← Resource ← DTO ← Service
```

## Stack

- PHP 8.3+ (developed on 8.6), Laravel 13, API-only
- SQLite by default (`database/database.sqlite`), MySQL by changing `DB_*` in `.env`
- PHPUnit (`php artisan test`), Laravel Pint for formatting
- No extra runtime packages, no npm. No Sanctum: the exercise has no auth.
- Drivers that would need extra tables are switched off: `SESSION_DRIVER=array`, `CACHE_STORE=file`, `QUEUE_CONNECTION=sync`.

## Layout

```text
backend/
├── app/Http/Responses/ApiResponse.php            # The envelope: success(), error(), fromThrowable()
├── app/Modules/Employee/                         # The whole feature
│   ├── Controllers/EmployeeController.php        # Thin: service interface in, ApiResponse::success(Resource) out
│   ├── Database/
│   │   ├── Factories/EmployeeFactory.php         # Test data
│   │   ├── Migrations/…_create_employees_table.php  # Loaded by the provider
│   │   └── Seeders/EmployeeSeeder.php            # Demo data: every spec §2 case, dates relative to today
│   ├── DTO/EmployeeDTO.php                       # Model + years_of_service + is_highlighted
│   ├── Exceptions/EmployeeNotFoundException.php  # A NotFoundHttpException: the renderer makes the 404 envelope
│   ├── Models/Employee.php                       # Eloquent model, casts
│   ├── Providers/EmployeeServiceProvider.php     # Bindings + loads routes and migrations
│   ├── Repositories/
│   │   ├── Contracts/EmployeeRepositoryInterface.php
│   │   └── EmployeeRepository.php                # Queries only
│   ├── Resources/EmployeeResource.php            # DTO → JSON keys of spec §4
│   ├── Routes/api.php                            # Route::prefix('api/employees')
│   └── Services/
│       ├── Contracts/EmployeeServiceInterface.php
│       ├── Contracts/EmployeeTenurePolicyInterface.php
│       ├── EmployeeService.php                   # Business logic: builds DTOs for today
│       └── EmployeeTenurePolicy.php              # The 5-year rule, pure (today passed in)
├── bootstrap/
│   ├── app.php            # API-only routing (health check); every api/* error → ApiResponse::fromThrowable()
│   └── providers.php      # One provider per module
├── database/seeders/DatabaseSeeder.php   # Calls each module's seeder
└── tests/
    ├── Unit/Modules/Employee/EmployeeTenurePolicyTest.php
    └── Feature/Modules/Employee/EmployeeApiTest.php
```

Add a module folder only when it's needed (`Requests/`, `Enums/`, `Events/`, `Jobs/`, `Observers/`). A new feature = a new folder in `app/Modules/` + one line in `bootstrap/providers.php`.

## Layer rules

- **Controllers:** one short method per endpoint. Inject the **service interface**. Return `ApiResponse::success()` with a Resource (or resource collection). No business logic, no repository or DB calls, no try/catch. Input validation (when added) goes in a Form Request in `Requests/`.
- **Services:** all business logic. Inject repository and policy **interfaces**. Never query the database. Throw the module's exceptions.
- **Policy:** the highlight rule lives only in `EmployeeTenurePolicy`. It receives "today", so unit tests pass any date. The threshold is `HIGHLIGHT_MIN_YEARS`.
- **Repositories:** implement their `Contracts/` interface. Queries only, no business rules. No cache layer: the table is tiny (add one behind the interface if it ever isn't).
- **DTOs:** immutable (`final readonly`); the service returns them and the Resource reads them.
- **Resources:** the only place that names JSON keys.
- **Provider:** binds every interface (`$bindings`), defines the module's rate limit (`RateLimiter::for('employees', …)`, `REQUESTS_PER_MINUTE` per IP) and loads its routes and migrations. Routes use it with `throttle:employees`.
- **Modules don't reach into each other's repositories or models.** If one ever needs another, it goes through the other module's service interface.

## Responses and errors

One envelope for everything (spec §4), built in two places only:

- **Success:** `ApiResponse::success($resource, 'Employees retrieved successfully.')` → `{"status": true, "message": "…", "data": …}`. The Resource still names every key inside `data`.
- **Error:** throw an exception; the renderer in `bootstrap/app.php` calls `ApiResponse::fromThrowable()` → `{"status": false, "message": "…", "data": null}` with the right status: `404` (unknown employee or route), `405`, `422` with `errors`, `401`, `429` (rate limit), `500`. Headers such as `Allow` and `Retry-After` are kept.
- A feature's "not found" extends `NotFoundHttpException` with its own message; it needs no `render()`.
- **Never leak internals:** a `500` says "Something went wrong on our side. Please try again." unless `APP_DEBUG=true`, and Laravel's "No query results for model [App\…]" is replaced by the plain status text.

## Code style (backend)

- `declare(strict_types=1);` in every PHP file in `app/`, `database/` and `tests/`.
- `final` classes by default (Eloquent models excepted); `private readonly` promoted constructor properties.
- Typed parameters and return types everywhere; PHPDoc only for collection/array shapes.
- PascalCase classes, snake_case DB columns and JSON keys.
- `config()` in app code; `env()` only inside `config/*.php`.
- Run `./vendor/bin/pint` before finishing a step.

## Database

- One migration per table change, inside the module's `Database/Migrations`, always reversible; never edit a committed migration.
- Index frequently filtered/sorted columns (`name`); `employee_code` and `email` are unique.

## Tests

- **Unit:** `EmployeeTenurePolicy` against every row of spec §2 (exactly 5 years, 5 years + 1 day, inactive, future date, 29 Feb both ways) with fixed dates. No database.
- **Feature:** `RefreshDatabase` + frozen time (`$this->travelTo(...)`): list returns 200 in the envelope, all rows sorted by name, exact keys; show returns the 404 envelope for an unknown id; unknown routes, wrong methods and unexpected errors use the envelope too; request 61 in a minute gets the `429` envelope with `Retry-After`, and a minute later requests work again.
- `php artisan test` green before a phase is ticked.

## Anti-patterns (rejected)

- Feature code outside its module (`app/Models`, `app/Http`, `app/Exceptions`, global helpers). The one exception is cross-module HTTP plumbing in `app/Http/Responses/`.
- Business logic in controllers, resources, models or routes.
- Depending on concrete classes across layers instead of interfaces.
- Services running queries; repositories holding business rules.
- Building the envelope by hand (`response()->json([...])`) or catching exceptions in controllers to format them.
- `env()` outside `config/`; catching `\Exception` just to log and re-throw.
