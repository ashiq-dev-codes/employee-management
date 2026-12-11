# Employee Management: API (backend)

The Laravel API behind the app. An **admin signs in**, gets a token, and uses it to **list, add, edit and delete employees**. Each employee comes back with `years_of_service` and `is_highlighted` (active, more than 5 years of service), which the API works out, so the app only displays them.

- **Stack:** PHP 8.3+, Laravel 13 (API only), Laravel Sanctum (sign-in tokens), SQLite by default.
- **Part of:** [the Employee Management project](../README.md). The Flutter app is in [../frontend](../frontend/README.md).

## Contents

1. [Run it](#run-it)
2. [Try it](#try-it)
3. [How it works](#how-it-works)
4. [Where things are](#where-things-are)
5. [Configuration](#configuration)
6. [Tests](#tests)
7. [Troubleshooting](#troubleshooting)
8. [More docs](#more-docs)

## Run it

You need **PHP 8.3+** and **Composer 2** (macOS: `brew install php composer`). No database server: SQLite is built into PHP.

```bash
cd backend
composer setup    # once: packages, .env, app key, the SQLite file, tables, demo data
composer dev      # serves the API on http://127.0.0.1:8000
```

| Command | When |
| --- | --- |
| `composer setup` | Once, after cloning |
| `composer dev` (or `php artisan serve`) | Every time you want the API running |
| `php artisan migrate:fresh --seed` | To reset the demo data. It **deletes every row** and loads the demo data again, with dates relative to today, so every edge case of the rule is on screen again |
| `php artisan test` | To run the tests |

In VS Code the same commands are in **Run and Debug**: `backend (first-time setup)`, `backend`, `backend (reset demo data)`, `backend tests`, `backend (database shell)`.

### The demo data

| Who | Sign-in | What it is |
| --- | --- | --- |
| Admin | `admin@example.com` / `password` | The only account that can use the app. **Demo only:** never seed it on a real server. |
| 20 employees | Cannot sign in (no password) | Asha Rao, Rahul Menon, …: every case of the 5-year rule (exactly 5 years, 5 years + 1 day, inactive, not started yet, …) |

## Try it

Sign in, keep the token, then call any employee route with it:

```bash
TOKEN=$(curl -s -X POST http://127.0.0.1:8000/api/auth/login -H 'Accept: application/json' \
  -d email=admin@example.com -d password=password | php -r 'echo json_decode(stream_get_contents(STDIN))->data->token;')

curl -H "Authorization: Bearer $TOKEN" -H 'Accept: application/json' http://127.0.0.1:8000/api/employees
```

Every endpoint, request and response is in **[docs/api.md](docs/api.md)**.

## How it works

### One request, step by step

```text
Flutter app ──HTTP──▶ Route ─▶ auth:sanctum ─▶ admin ─▶ throttle ─▶ Form Request ─▶ Controller
                                (token valid?)  (admin?)  (too many?)   (input valid?)       │
                                                                                            ▼
Flutter app ◀──JSON── Resource ◀── DTO ◀──────────────────────────────────────────────── Service
                     (names the keys)  (employee + years + highlight)                  │       │
                                                                                       ▼       ▼
                                                                              Repository   EmployeeTenurePolicy
                                                                                  │         (the 5-year rule)
                                                                                  ▼
                                                                          Model ─▶ SQLite file
```

Each step has one job. If a check fails (bad token, not an admin, bad input, unknown id), the request stops there and the error goes back in the same JSON shape as a success, with the right HTTP status.

| Layer | Its one job | Flutter comparison |
| --- | --- | --- |
| **Route** | Which URL runs which controller method, and which checks run first | A route table |
| **Middleware** (`auth:sanctum`, `admin`, `throttle`) | Gatekeepers: valid token? admin? not too many requests? | A Dio interceptor that can stop a request |
| **Form Request** | Validates and cleans the input (trims text, lower-cases emails) | A form's `validator`s, on the server |
| **Controller** | One short method per endpoint: call the service, return the response | A page that only calls the cubit |
| **Service** | The business logic | A cubit |
| **Policy** (`EmployeeTenurePolicy`) | The 5-year rule, pure: "today" is passed in | A pure function you can unit-test |
| **Repository** | Reads and writes the database | A repo / data source |
| **Model** | One table row as an object | A model class |
| **DTO / Resource** | The data handed back, then the exact JSON keys | `toJson()` |

### The 5-year rule

`EmployeeTenurePolicy::isHighlighted()` is the **only** place the rule lives: highlighted when the employee is **active** and joined **before** today minus 5 years. Exactly 5 years is not highlighted; 5 years and 1 day is; 29 February is handled. It is worked out on every request, never stored, so it is always right for today. Every case: [spec §2](../docs/spec.md#2-business-rule-the-core-of-the-exercise).

### Sign-in and roles

- `POST /api/auth/login` checks the email and password, then the role. Only an **admin** gets a token. A wrong email and a wrong password get the **same** answer, so nobody can find out which emails exist.
- The token (Laravel Sanctum) is stored **hashed** in `personal_access_tokens`, expires after **7 days**, and is deleted on sign-out.
- Every other route needs that token **and** the admin role. That is checked here on the server. The app hiding screens is only for convenience.

### Two tables: users and employees

- **`users`**: who can sign in (name, email, password, role `admin` or `employee`).
- **`employees`**: the HR record (code, designation, department, joining date, active), linked to a user by `user_id`.

Adding an employee writes both in **one transaction**. Deleting the user deletes the employee with it. An employee's user has no password, so they can't sign in yet; employee self-service later needs no table change.

### Errors

One JSON shape for everything, success or error:

```json
{ "status": false, "message": "Employee not found.", "data": null }
```

One exception renderer (`bootstrap/app.php`) turns every error into it, including Laravel's own 404, 405 and 500. So no controller needs a try/catch. A `500` never shows internal details unless `APP_DEBUG=true`.

## Where things are

Each feature is a **module**: one folder holding everything it owns. Delete the folder and the feature is gone.

```text
backend/
├── app/Http/Responses/ApiResponse.php   # the one JSON shape (success and error)
├── app/Modules/
│   ├── Auth/                             # users, roles, sign-in, tokens
│   └── Employee/                         # employees, the 5-year rule, add/edit/delete
│       ├── Controllers/  Requests/  Services/  Repositories/  Models/
│       ├── DTO/  Resources/  Exceptions/  Routes/  Providers/
│       └── Database/  (Migrations/, Factories/, Seeders/)
├── bootstrap/app.php                     # routing + the one error renderer
├── config/                               # settings (sanctum.php: token expiry)
├── database/database.sqlite              # the database file (not in git)
└── tests/  (Unit/, Feature/)
```

| I want to… | Go to |
| --- | --- |
| Change the 5-year rule | `app/Modules/Employee/Services/EmployeeTenurePolicy.php` (and its test) |
| Change a validation rule or message | `app/Modules/Employee/Requests/EmployeeRequest.php` |
| Change the JSON of an employee | `app/Modules/Employee/Resources/EmployeeResource.php` |
| Add an endpoint | the module's `Routes/api.php` → `Controllers/` → `Services/` |
| Change the demo data | `app/Modules/Employee/Database/Seeders/EmployeeSeeder.php` |
| Add a column | a **new** migration in the module's `Database/Migrations/` (never edit an old one) |
| Change the token lifetime | `config/sanctum.php` (`expiration`, in minutes) |

The full conventions (layer rules, naming, what not to do) are in [AGENTS.md](AGENTS.md).

## Configuration

Settings come from `backend/.env` (created by `composer setup` from `.env.example`; never committed). The ones that matter here:

| Key | Default | Meaning |
| --- | --- | --- |
| `APP_DEBUG` | `true` | Shows real error messages. **Must be `false` on a server.** |
| `DB_CONNECTION` | `sqlite` | `sqlite` uses `database/database.sqlite`. For MySQL see [docs/database.md](docs/database.md#switch-to-mysql). |
| `CACHE_STORE` | `file` | Where rate-limit counters live |
| `SESSION_DRIVER` / `QUEUE_CONNECTION` | `array` / `sync` | Off: an API with tokens needs no sessions or queue tables |

Fixed limits (in the module providers): **60 requests a minute** per signed-in user on employees, **5 sign-in attempts a minute** per email and IP.

## Tests

```bash
php artisan test                       # all 145
php artisan test --testsuite=Unit      # logic only: no database, no HTTP (under a second)
php artisan test --testsuite=Feature   # every endpoint over HTTP, on an in-memory database
```

| Suite | What it checks |
| --- | --- |
| `tests/Unit` | The rule table (every edge case with fixed dates); `EmployeeService` and `AuthService` with in-memory repositories; every error → its status and message |
| `tests/Feature` | Every endpoint: sign-in and roles, 401 / 403 on every route, add / edit / delete, every validation message, 404 / 405 / 429 / 500, the data migration |

Tests never touch `database/database.sqlite`: they use an in-memory database. The full-app test of both apps together is `scripts/test.sh e2e` from the project root ([../README.md](../README.md#tests)).

## Troubleshooting

| Problem | Fix |
| --- | --- |
| `Database file at path [...] does not exist` | `touch database/database.sqlite && php artisan migrate:fresh --seed` |
| `No application encryption key` | `php artisan key:generate` |
| `Address already in use` on port 8000 | Another server is running: stop it, or `php artisan serve --port=8001` |
| Every employee route answers `401` | Send `Authorization: Bearer <token>`; get a new token if it expired or you signed out |
| `403 Only admins can use this app.` | That account is an employee: sign in as the admin |
| Sign-in answers `429` | 5 tries a minute: wait a minute (or `php artisan cache:clear`) |
| Highlights look wrong after a few days | The demo dates are relative to the day you seeded: `php artisan migrate:fresh --seed` |

## More docs

| Doc | Read it for |
| --- | --- |
| [docs/api.md](docs/api.md) | Every endpoint with requests, responses and errors |
| [docs/database.md](docs/database.md) | How the SQLite file works, the tables, and **how to open and query it** (GUI apps, terminal) |
| [AGENTS.md](AGENTS.md) | Conventions for anyone changing the code |
| [../docs/spec.md](../docs/spec.md) | The contract: rule, data model, API, tests |
