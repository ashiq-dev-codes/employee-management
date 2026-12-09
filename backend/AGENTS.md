# Backend — agent notes

The Laravel API for Employee Management. Read [../AGENTS.md](../AGENTS.md) first (principles, clean DDD layers, git rules); this file adds backend conventions.

## Stack

- PHP 8.3+ (developed on 8.6), Laravel 13
- SQLite by default (`database/database.sqlite`), MySQL by changing `DB_*` in `.env`
- PHPUnit (Laravel's test runner: `php artisan test`)
- `psr/clock` (`Psr\Clock\ClockInterface`, already installed with Laravel) for "today"

No other runtime packages. Sanctum comes with `php artisan install:api`; the exercise has no auth, so don't use it.

## Layout

Laravel's own folders stay where Laravel expects them (`config/`, `database/`, `routes/`, `bootstrap/`). Feature code lives under `app/Features/<Feature>/`, split into the four DDD layers.

```text
backend/
├── app/
│   ├── Features/
│   │   └── Employees/
│   │       ├── Domain/
│   │       │   ├── Entities/Employee.php                  # Immutable entity + the highlight rule. Pure PHP.
│   │       │   ├── Repositories/EmployeeRepository.php    # Interface: all(), find(id)
│   │       │   └── Exceptions/EmployeeNotFound.php
│   │       ├── Application/
│   │       │   ├── ListEmployees.php                      # Use case: all employees, sorted by name
│   │       │   └── GetEmployee.php                        # Use case: one employee or EmployeeNotFound
│   │       ├── Infrastructure/
│   │       │   ├── Persistence/EmployeeModel.php          # Eloquent model for the `employees` table
│   │       │   ├── Persistence/EloquentEmployeeRepository.php  # Implements the interface, maps model → entity
│   │       │   └── EmployeesServiceProvider.php           # Binds the interface to the Eloquent repository
│   │       └── Http/
│   │           ├── Controllers/EmployeeController.php     # index, show; calls the use cases
│   │           └── Resources/EmployeeResource.php         # Entity → JSON shape of spec §4
│   └── Providers/AppServiceProvider.php                   # Binds ClockInterface
├── bootstrap/
│   ├── app.php            # Routing (api), EmployeeNotFound → 404 JSON
│   └── providers.php      # Registers EmployeesServiceProvider
├── database/
│   ├── migrations/        # create_employees_table
│   ├── factories/EmployeeModelFactory.php
│   └── seeders/           # DatabaseSeeder → EmployeeSeeder (every spec §2 case, dates relative to today)
├── routes/api.php
└── tests/
    ├── Unit/Features/Employees/Domain/EmployeeTest.php     # The rule, no framework, no DB
    └── Feature/Features/Employees/EmployeeApiTest.php       # HTTP + database
```

Namespaces follow folders: `App\Features\Employees\Domain\Entities\Employee`.

## Layer rules

- **Domain** is plain PHP: no `Illuminate\*`, no Eloquent, no `now()` or `config()`. `Employee` is a `final readonly class`; the rule methods take `DateTimeImmutable $today`.
- **Application** use cases are small invokable classes (`__invoke`) that get the repository interface and `ClockInterface` through the constructor. They return entities; they don't know about HTTP.
- **Infrastructure** is the only layer that touches Eloquent. The repository maps every `EmployeeModel` to an `Employee` entity before returning it; models never leave this layer.
- **Http** is thin: the controller calls a use case and returns a Resource. Input validation (if any is added) goes in a Form Request.
- **Errors:** domain exceptions are mapped to HTTP in `bootstrap/app.php` (`EmployeeNotFound` → `404 {"message": "Employee not found."}`). Never `try/catch` in controllers just to build a response.
- **The highlight threshold** (5 years) is a named constant on the entity, not a magic number.

## Code style (backend)

- `declare(strict_types=1);` at the top of every PHP file in `app/` and `tests/`.
- Constructor property promotion and `readonly` where possible. Typed properties, parameters and return types everywhere; PHPDoc only for array shapes (`@return list<Employee>`).
- JSON keys are snake_case (Laravel default); the Resource is the only place that defines them.
- Dates in JSON as `Y-m-d`.
- Use `config()` in app code; `env()` only inside `config/*.php`.
- Format with Laravel Pint (`./vendor/bin/pint`), which ships with Laravel.

## Database

- One migration per table change; never edit a migration after it's committed.
- `employee_code` and `email` are unique; `joining_date` is a `date`; `is_active` a boolean defaulting to `true`.
- The seeder must cover every row of the spec §2 table, with dates relative to `now()`, so the demo is correct on any day.

## Tests

- **Unit tests** cover the domain rule: every row of spec §2, including exactly 5 years, 5 years + 1 day, inactive, a future date and 29 Feb. They build entities directly and pass a fixed `$today`; no database, no Laravel boot.
- **Feature tests** use `RefreshDatabase` and freeze time (`$this->travelTo(...)`): list returns 200, all rows, sorted by name, exact JSON keys; show returns 404 JSON for an unknown id.
- `php artisan test` must be green before a phase is ticked.

## Anti-patterns (rejected)

- Business rules in controllers, Resources, Eloquent models or Blade.
- Returning Eloquent models from the repository or the API.
- `now()` / `Carbon::now()` inside the domain or use cases (use the injected clock).
- `env()` outside `config/`.
- Catching `\Exception` to log and re-throw.
- Stack traces in API responses (`APP_DEBUG=false` outside local).
