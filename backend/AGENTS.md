# Backend — agent notes

The Laravel API for Employee Management. Read [../AGENTS.md](../AGENTS.md) first (principles, git rules); this file adds backend conventions.

## Architecture: self-contained modules

The backend uses the **module pattern I worked with at MVP on the epic_api backend** (InstructorBooking module): Controllers → Services → Repositories, interfaces in `Contracts/`, DTOs, Resources, and a service provider per module. It keeps that shape but fixes what made it hard to work with:

| epic_api habit | Here |
| --- | --- |
| Module code spread across `app/Exceptions`, `app/Helpers`, `app/Models`, `database/` | **Everything a feature owns lives in its module**, including migrations, factory, seeder and exceptions. Delete the folder and the feature is gone. |
| Global helper functions (`successResponse()` …) | None. Laravel's API Resources and exception rendering already give one consistent JSON shape. |
| try/catch + `ErrorHandler` in every controller method | Exceptions render themselves (`render()`); controllers stay one line per action. |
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
├── app/Modules/Employee/                         # The whole feature
│   ├── Controllers/EmployeeController.php        # Thin: service interface in, Resource out
│   ├── Database/
│   │   ├── Factories/EmployeeFactory.php         # Test data
│   │   ├── Migrations/…_create_employees_table.php  # Loaded by the provider
│   │   └── Seeders/EmployeeSeeder.php            # Demo data: every spec §2 case, dates relative to today
│   ├── DTO/EmployeeDTO.php                       # Model + years_of_service + is_highlighted
│   ├── Exceptions/EmployeeNotFoundException.php  # render() → 404 {"message": …}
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
│   ├── app.php            # API-only routing (health check), JSON errors for api/*
│   └── providers.php      # One provider per module
├── database/seeders/DatabaseSeeder.php   # Calls each module's seeder
└── tests/
    ├── Unit/Modules/Employee/EmployeeTenurePolicyTest.php
    └── Feature/Modules/Employee/EmployeeApiTest.php
```

Add a module folder only when it's needed (`Requests/`, `Enums/`, `Events/`, `Jobs/`, `Observers/`). A new feature = a new folder in `app/Modules/` + one line in `bootstrap/providers.php`.

## Layer rules

- **Controllers:** one short method per endpoint. Inject the **service interface**. Return a Resource (or resource collection). No business logic, no repository or DB calls, no try/catch. Input validation (when added) goes in a Form Request in `Requests/`.
- **Services:** all business logic. Inject repository and policy **interfaces**. Never query the database. Throw the module's exceptions.
- **Policy:** the highlight rule lives only in `EmployeeTenurePolicy`. It receives "today", so unit tests pass any date. The threshold is `HIGHLIGHT_MIN_YEARS`.
- **Repositories:** implement their `Contracts/` interface. Queries only, no business rules. No cache layer: the table is tiny (add one behind the interface if it ever isn't).
- **DTOs:** immutable (`final readonly`); the service returns them and the Resource reads them.
- **Resources:** the only place that names JSON keys.
- **Provider:** binds every interface (`$bindings`) and loads the module's routes and migrations.
- **Modules don't reach into each other's repositories or models.** If one ever needs another, it goes through the other module's service interface.

## Responses and errors

Laravel's own formats, nothing custom:

- Success: `{"data": …}` (API Resource wrapping).
- Error: `{"message": "…"}` with the right status (`404` for an unknown employee or route, `422` with `errors` for validation).
- Never leak stack traces: `APP_DEBUG=false` outside local.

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
- **Feature:** `RefreshDatabase` + frozen time (`$this->travelTo(...)`): list returns 200, all rows sorted by name, exact keys; show returns 404 `{"message"}` for an unknown id.
- `php artisan test` green before a phase is ticked.

## Anti-patterns (rejected)

- Feature code outside its module (`app/Models`, `app/Http`, `app/Exceptions`, global helpers).
- Business logic in controllers, resources, models or routes.
- Depending on concrete classes across layers instead of interfaces.
- Services running queries; repositories holding business rules.
- Custom response envelopes or helper functions on top of Resources.
- `env()` outside `config/`; catching `\Exception` just to log and re-throw.
