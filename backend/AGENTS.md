# Backend — agent notes

The Laravel API for Employee Management. Read [../AGENTS.md](../AGENTS.md) first (principles, git rules); this file adds backend conventions.

## Architecture: self-contained modules

The backend uses the **module pattern I worked with at MVP on the epic_api backend** (InstructorBooking module): Controllers → Services → Repositories, interfaces in `Contracts/`, DTOs, Resources, and a service provider per module. It keeps that shape but fixes what made it hard to work with:

| epic_api habit | Here |
| --- | --- |
| Module code spread across `app/Exceptions`, `app/Helpers`, `app/Models`, `database/` | **Everything a feature owns lives in its module**, including migrations, factory, seeder and exceptions. Delete the folder and the feature is gone. |
| Global helper functions (`successResponse()` …) | The same `status` / `message` / `data` envelope, from **one class**, `App\Http\Responses\ApiResponse`. No global functions, nothing to autoload. |
| try/catch + `ErrorHandler` in every controller method | **One exception renderer** (`bootstrap/app.php`) turns every API error, ours or Laravel's, into the envelope. Controllers have no try/catch and stay one statement per action. |
| Skeleton leftovers nobody uses | Removed: no `app/Models/User`, no web routes or Blade views, no Vite/npm, no empty base controller or provider. API-only. The `User` model lives in the `Auth` module. |

Two modules: **`Auth`** (users, roles, sign-in, Sanctum tokens) and **`Employee`** (HR records and the 5-year rule). `Employee` depends on `Auth`, never the reverse.

Request flow, one direction only:

```text
Route → auth:sanctum → admin → throttle → FormRequest → Controller → Service ──→ Repository → Model (DB)
                                                                          └──→ TenurePolicy (the 5-year rule)
Controller ← Resource ← DTO ← Service
```

## Stack

- PHP 8.3+ (developed on 8.6), Laravel 13, API-only
- SQLite by default (`database/database.sqlite`), MySQL by changing `DB_*` in `.env`
- PHPUnit (`php artisan test`), Laravel Pint for formatting
- One extra runtime package: **Laravel Sanctum** (API tokens: hashed storage, expiry, revocation; the declared stack). Its config is ours (`config/sanctum.php`: tokens only, no cookie/session auth, 7-day expiry) and its migration lives in the `Auth` module. No npm.
- **Scramble** (`dedoc/scramble`): Swagger / OpenAPI docs generated from the routes, Form Requests and Resources, at `/docs/api` in local only. Its one setting (title, Bearer auth) is `app/Providers/ApiDocsServiceProvider.php`, the only provider outside a module: docs describe the whole API.
- Dev only: **Laravel Debugbar** (`barryvdh/laravel-debugbar`, as in epic_api): each request's SQL queries, count, duplicates and timings in `storage/debugbar/`, browsed at `/_debugbar/open`. Off in tests (`phpunit.xml`).
- Drivers that would need extra tables are switched off: `SESSION_DRIVER=array`, `CACHE_STORE=file`, `QUEUE_CONNECTION=sync`.

## Layout

```text
backend/
├── app/Http/Responses/ApiResponse.php            # The envelope: success(), error(), fromThrowable()
├── app/Modules/Auth/                             # Users, roles, sign-in
│   ├── Controllers/AuthController.php            # login, me, logout
│   ├── Database/
│   │   ├── Factories/UserFactory.php             # Employee user (no password) by default; admin() state
│   │   ├── Migrations/…_create_users_table.php, …_create_personal_access_tokens_table.php
│   │   └── Seeders/AdminSeeder.php               # admin@example.com / password (demo only)
│   ├── Enums/UserRole.php                        # admin | employee
│   ├── Exceptions/AdminOnlyException.php         # 403 "Only admins can use this app."
│   ├── Middleware/EnsureUserIsAdmin.php          # Alias `admin`, runs after auth:sanctum
│   ├── Models/User.php                           # Authenticatable + HasApiTokens; role cast, password hashed + hidden
│   ├── Providers/AuthServiceProvider.php         # Bindings, `login` rate limit, `admin` alias, routes, migrations
│   ├── Repositories/
│   │   ├── Contracts/UserRepositoryInterface.php
│   │   └── UserRepository.php                    # Find by email, create / revoke tokens
│   ├── Requests/LoginRequest.php                 # email (trimmed, lower-cased), password
│   ├── Resources/UserResource.php, AuthTokenResource.php
│   ├── Routes/api.php                            # Route::prefix('api/auth')
│   └── Services/
│       ├── Contracts/AuthServiceInterface.php
│       └── AuthService.php                       # Credentials + role check, token expiry
├── app/Modules/Employee/                         # The HR records and the rule
│   ├── Controllers/EmployeeController.php        # index, show, store, update, destroy
│   ├── Database/
│   │   ├── Factories/EmployeeFactory.php         # Creates its user through UserFactory; withUser([...])
│   │   ├── Migrations/…_create_employees_table.php, …_move_employee_names_and_emails_to_users.php
│   │   └── Seeders/EmployeeSeeder.php            # Demo data via the repository: every spec §2 case, dates relative to today
│   ├── DTO/
│   │   ├── EmployeeData.php                      # Validated add/edit input
│   │   └── EmployeeDTO.php                       # Model + years_of_service + is_highlighted
│   ├── Exceptions/EmployeeNotFoundException.php  # A NotFoundHttpException: the renderer makes the 404 envelope
│   ├── Models/Employee.php                       # Eloquent model, casts, belongsTo User
│   ├── Providers/EmployeeServiceProvider.php     # Bindings, `employees` rate limit, routes and migrations
│   ├── Repositories/
│   │   ├── Contracts/EmployeeRepositoryInterface.php
│   │   └── EmployeeRepository.php                # Queries; writes employee + user in one transaction
│   ├── Requests/
│   │   ├── EmployeeRequest.php                   # The spec §4 validation table, once (abstract)
│   │   ├── StoreEmployeeRequest.php
│   │   └── UpdateEmployeeRequest.php             # 404 for an unknown id; may keep its own email
│   ├── Resources/EmployeeResource.php            # DTO → JSON keys of spec §4
│   ├── Routes/api.php                            # Route::prefix('api/employees'), auth:sanctum + admin + throttle
│   └── Services/
│       ├── Contracts/EmployeeServiceInterface.php
│       ├── Contracts/EmployeeTenurePolicyInterface.php
│       ├── EmployeeService.php                   # Business logic: builds DTOs for today, add / edit / delete
│       └── EmployeeTenurePolicy.php              # The 5-year rule, pure (today passed in)
├── bootstrap/
│   ├── app.php            # API-only routing; guests get 401 (no login redirect); every api/* error → ApiResponse::fromThrowable()
│   └── providers.php      # One provider per module
├── config/auth.php        # Default guard `sanctum`, users provider → Auth module's User
├── config/sanctum.php     # Tokens only, 7-day expiry
├── database/seeders/DatabaseSeeder.php   # AdminSeeder, then EmployeeSeeder
└── tests/
    ├── Unit/
    │   ├── Http/ApiResponseTest.php                  # Every error type → its status, message and headers
    │   └── Modules/
    │       ├── Auth/AuthServiceTest.php, Fakes/InMemoryUserRepository.php
    │       └── Employee/EmployeeTenurePolicyTest.php, EmployeeServiceTest.php, Fakes/InMemoryEmployeeRepository.php
    ├── Feature/Modules/Auth/AuthApiTest.php
    └── Feature/Modules/Employee/
        ├── EmployeeApiTest.php                   # List, show, errors, rate limit
        ├── EmployeeAccessTest.php                # 401 / 403 on every endpoint
        ├── EmployeeWriteApiTest.php              # Create, update, delete
        ├── EmployeeValidationTest.php            # Every row of the validation table
        └── MoveEmployeesToUsersMigrationTest.php # v1 → v2 data move, up and down
```

Add a module folder only when it's needed (`Requests/`, `Enums/`, `Events/`, `Jobs/`, `Observers/`). A new feature = a new folder in `app/Modules/` + one line in `bootstrap/providers.php`.

## Layer rules

- **Controllers:** one short method per endpoint (a void action such as `destroy` or `logout` calls the service, then returns the envelope). Inject the **service interface**. Return `ApiResponse::success()` with a Resource (or resource collection). No business logic, no repository or DB calls, no try/catch.
- **Requests:** all input validation, in a Form Request in `Requests/`. Trim text and lower-case emails in `prepareForValidation()`; custom messages are the spec §4 wording. Shared rules live in one abstract request. A request hands the service an immutable DTO (`toData()`), never the raw array.
- **Services:** all business logic. Inject repository and policy **interfaces**. Never query the database. Throw the module's exceptions.
- **Auth:** `AuthService` owns sign-in: unknown email, wrong password and a user with no password all get the same `422` (and always run one hash check, so timing doesn't reveal which emails exist); a non-admin with the right password gets `403`. Tokens expire after `config('sanctum.expiration')` minutes. Every route except `POST /api/auth/login` uses `auth:sanctum` + `admin`.
- **Policy:** the highlight rule lives only in `EmployeeTenurePolicy`. It receives "today", so unit tests pass any date. The threshold is `HIGHLIGHT_MIN_YEARS`.
- **Repositories:** implement their `Contracts/` interface. Queries only, no business rules. No cache layer: the table is tiny (add one behind the interface if it ever isn't).
- **DTOs:** immutable (`final readonly`); the service returns them and the Resource reads them.
- **Resources:** the only place that names JSON keys.
- **Provider:** binds every interface (`$bindings`), defines the module's rate limit and loads its routes and migrations. `employees`: `REQUESTS_PER_MINUTE` per signed-in user. `login`: `LOGIN_ATTEMPTS_PER_MINUTE` per email + IP. Routes use them with `throttle:<name>`.
- **Modules don't reach into each other's repositories or services, with one declared dependency:** `Employee` depends on `Auth` (an employee *has* a user), never the reverse. `Employee` uses `Auth`'s `User` model and `UserRole` enum only for the Eloquent relation and the shared transaction that writes both tables, and validates email uniqueness against the `users` table. `Auth` knows nothing about employees.

## Responses and errors

One envelope for everything (spec §4), built in two places only:

- **Success:** `ApiResponse::success($resource, 'Employees retrieved successfully.')` → `{"status": true, "message": "…", "data": …}`. The Resource still names every key inside `data`.
- **Error:** throw an exception; the renderer in `bootstrap/app.php` calls `ApiResponse::fromThrowable()` → `{"status": false, "message": "…", "data": null}` with the right status: `401` (no, bad or expired token), `403` (not an admin), `404` (unknown employee or route), `405`, `422` with `errors`, `429` (rate limit), `500`. Headers such as `Allow` and `Retry-After` are kept.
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

- One migration per table change, inside the module's `Database/Migrations`, always reversible; never edit a committed migration. Data migrations use the query builder, not models, so they keep working when the models change.
- Index frequently filtered/sorted columns (`users.role`, `employees.department`); `users.email`, `employees.employee_code` and `employees.user_id` are unique. Deleting a user cascades to its employee.
- `employee_code` is `EMP-` + id padded to 4 digits, set by the repository after the insert (inside the transaction), never editable.

## Tests

- **Unit (logic, no database):** `EmployeeTenurePolicy` against every row of spec §2 (exactly 5 years, 5 years + 1 day, inactive, future date, 29 Feb both ways) with fixed dates. `EmployeeService` and `AuthService` with the in-memory repositories in `tests/Unit/Modules/<Module>/Fakes/` (they implement the real `Contracts/` interfaces and record every write). `ApiResponse::fromThrowable()` for every error type. Models are built with `new`, never saved.
- **Feature:** `RefreshDatabase` + frozen time (`$this->travelTo(...)`), signed in with `Sanctum::actingAs()` (`actingAsAdmin()` in `TestCase`), or with a real token where the token itself is under test:
  - Auth: login returns token, `expires_at` and user; unknown email and wrong password give the same `422`; employee (even with a password) `403`; no-password user can't sign in; attempt 6 `429`; `me`; `logout` revokes (then `401`); no, bad and expired token `401`.
  - Access: every employee endpoint `401` without a token, `403` with an employee's token, and the `401` envelope (not a redirect) without `Accept: application/json`.
  - List and show: `200` in the envelope, sorted by name, exact keys; `404` for an unknown id; unknown routes and wrong methods use the envelope; unexpected errors hide their details.
  - Create, update, delete: both tables written together, generated code, every validation rule with its message, own email allowed on update, `404` for unknown ids.
  - Rate limit: request 61 from one user `429` with `Retry-After`, another user unaffected, a minute later requests work again.
  - Migration: v1 rows get users, `down()` puts names and emails back (`migrate:rollback --step=1`, then `migrate`).
- The test app keeps the resolved auth guard between requests: call `$this->app['auth']->forgetGuards()` before reusing a revoked or expired token.
- `php artisan test` green before a phase is ticked.

## Anti-patterns (rejected)

- Feature code outside its module (`app/Models`, `app/Http`, `app/Exceptions`, global helpers). The one exception is cross-module HTTP plumbing in `app/Http/Responses/`.
- Business logic in controllers, resources, models or routes.
- Depending on concrete classes across layers instead of interfaces.
- Services running queries; repositories holding business rules.
- Building the envelope by hand (`response()->json([...])`) or catching exceptions in controllers to format them.
- `env()` outside `config/`; catching `\Exception` just to log and re-throw.
