# Employee Management

A **Laravel API** and a **Flutter app** that list every employee and highlight, in green, the ones who are **active** and have **more than 5 years** of service.

Built spec-first with an AI coding agent (Claude Code). The spec is the contract: [docs/spec.md](docs/spec.md).

| Desktop, light | Desktop, dark |
| --- | --- |
| ![Desktop, light mode](docs/screenshots/desktop-light.png) | ![Desktop, dark mode](docs/screenshots/desktop-dark.png) |

| Phone, light | Phone, dark | Details sheet | Server down |
| --- | --- | --- | --- |
| ![Phone, light mode](docs/screenshots/phone-light.png) | ![Phone, dark mode](docs/screenshots/phone-dark.png) | ![Employee details as a bottom sheet](docs/screenshots/phone-details.png) | ![Error state with Retry](docs/screenshots/phone-error.png) |

| Details on desktop |
| --- |
| ![Employee details as a dialog](docs/screenshots/desktop-details.png) |

## What it does

- `GET /api/employees` returns every employee with `years_of_service` and `is_highlighted`, worked out on the server for today's date, in one `{"status", "message", "data"}` envelope.
- The Flutter app shows them as a **table** on wide screens and as **compact rows** on phones and tablets. A highlighted employee has a green tint, a green border, a green bar on the leading edge **and** a "5+ yrs" badge, so the meaning never depends on colour alone.
- Stat cards (total, active, long service), a search-and-filter toolbar that stays pinned while scrolling, a sort menu (name, longest service, newest), a Refresh button and pull to refresh.
- Tap an employee for their details: a bottom sheet on phones, a dialog on wide screens, with copy-to-clipboard for the email.
- A shimmering skeleton while loading; error screens that say what went wrong (server down, too slow, too many requests, server error) with Retry; empty states with a way out (Refresh, Clear filters).
- Light and dark mode: follows the device by default, or pick Light or Dark from the app bar's Theme menu; the choice is saved for next time.
- Motion that switches off when the OS asks to reduce it.

**The rule** lives in one place, the backend's `EmployeeTenurePolicy`: highlighted when `is_active` and the joining date is **before** today minus 5 years. Exactly 5 years is not highlighted, 5 years and 1 day is, and 29 February is handled. The app renders `is_highlighted`; it never recomputes it. Every case is listed in [spec §2](docs/spec.md#2-business-rule-the-core-of-the-exercise).

## Prerequisites

| Part | Needs |
| --- | --- |
| Backend | PHP 8.3+ and Composer 2 (`brew install php composer` on macOS). SQLite is built into PHP, so no database server is needed. |
| Frontend | Flutter stable 3.50+ (Dart 3.14+), plus Chrome, Xcode (iOS / macOS) or Android Studio for the device you want. |

## Run it

**1. Backend** (terminal 1):

```bash
cd backend
composer setup
composer dev
```

`composer setup` installs packages, creates `.env`, generates the app key, creates the SQLite file, then migrates and seeds 20 employees whose dates are relative to today, so every edge case of the rule is always on screen. `composer dev` serves the API on `http://127.0.0.1:8000`.

Check it: `curl http://127.0.0.1:8000/api/employees`

**2. Frontend** (terminal 2):

```bash
cd frontend
flutter pub get
flutter run -d chrome
```

Use `-d macos`, an iOS simulator or an Android emulator the same way. The app finds the API on its own:

| Where the app runs | API URL it uses |
| --- | --- |
| Chrome, macOS, iOS simulator | `http://127.0.0.1:8000/api` (default) |
| Android emulator | `http://10.0.2.2:8000/api` (default: the emulator's address for your computer) |
| A real Android phone on USB | Run `adb reverse tcp:8000 tcp:8000` once, then `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api`. The phone's `localhost:8000` now reaches your computer over the cable, on any Wi-Fi. |

To see the error state, stop the API and tap **Refresh** or restart the app; start it again and tap **Retry**.

### Or from VS Code

Open the repo folder in VS Code (with the Flutter extension) and pick a configuration in **Run and Debug**:

| Configuration | What it does |
| --- | --- |
| **backend (first-time setup)** | `composer setup`, once after cloning |
| **full stack (backend + frontend)** | The API and the app together, on the device chosen in the status bar |
| frontend · backend | Either one on its own; the frontend also has profile, release and network-inspector variants |
| backend (reset demo data) | Re-seeds, so the date-relative demo data matches today again |
| backend tests · frontend tests | The two test suites |

Every frontend configuration first runs `adb reverse` for any connected Android phone or emulator, then uses `127.0.0.1`, so the same configuration works in Chrome, on macOS, in the iOS simulator, in the Android emulator and on a real phone.

## Run the tests

```bash
cd backend && php artisan test     # 26 tests: every row of the rule table, the envelope, 404 / 405 / 429 / 500
cd frontend && flutter analyze && flutter test   # 61 tests: envelope parsing, error messages, model, cubits, theme, rows, page flows, 200% text
```

## Use MySQL instead of SQLite

Create an empty database, then in `backend/.env`:

```dotenv
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=employee_management
DB_USERNAME=root
DB_PASSWORD=
```

and run `php artisan migrate:fresh --seed`. Nothing else changes.

## API

Every response, success or error, has the same envelope:

```json
{ "status": true, "message": "Employees retrieved successfully.", "data": [ ... ] }
{ "status": false, "message": "Employee not found.", "data": null }
```

The HTTP status code stays the source of truth; a validation error (`422`) adds `"errors": {"field": ["..."]}`. An unexpected error is a `500` with a generic message, never a stack trace.

| Method | Path | Response |
| --- | --- | --- |
| `GET` | `/api/employees` | `200`, `data`: every employee, sorted by name |
| `GET` | `/api/employees/{id}` | `200`, `data`: one employee; `404` "Employee not found." |
| any | unknown route or method | `404` / `405` in the same envelope |
| `GET` | `/api/employees*`, request 61 in a minute | `429` "Too Many Attempts." with `Retry-After` (60 requests a minute per IP) |
| `GET` | `/up` | `200` health check |

One employee:

```json
{
  "id": 1,
  "employee_code": "EMP-0001",
  "name": "Asha Rao",
  "email": "asha.rao@example.com",
  "designation": "Engineering Manager",
  "department": "Engineering",
  "joining_date": "2019-08-09",
  "is_active": true,
  "years_of_service": 7,
  "is_highlighted": true
}
```

## How it's built

```text
employee-management/
├── docs/        spec.md (the contract), todos.md (step-by-step plan), screenshots/
├── backend/     Laravel 13, API only: one self-contained module, app/Modules/Employee/
└── frontend/    Flutter: lib/feature/employee/, models in lib/core/model/
```

- **Backend:** Route → Controller → Service → Repository → Model, with interfaces in `Contracts/`, a DTO, an API Resource for the employee JSON, and the rule in `EmployeeTenurePolicy` (pure: "today" is passed in, so tests use fixed dates). The module owns everything, including its migration, factory, seeder and exception. The envelope is one class, `app/Http/Responses/ApiResponse.php`: controllers call `ApiResponse::success(...)`, and one exception renderer in `bootstrap/app.php` turns every error into the same shape, so no controller has a try/catch. Details: [backend/AGENTS.md](backend/AGENTS.md).
- **Frontend:** Page → Cubit → Repo → DataSource → Dio. `EmployeeModel` uses `CorextraJsonModel` from my [corextra](https://pub.dev/packages/corextra) package; two cubits (the list request, and the filter + search + sort). Details: [frontend/AGENTS.md](frontend/AGENTS.md).
- **Rules for any agent or developer** working in the repo: [AGENTS.md](AGENTS.md).

## How I used AI

The assignment asked for an AI agent and a spec-driven process. This is how it went.

1. **Spec first.** Before any code, the agent and I wrote [docs/spec.md](docs/spec.md): the rule with every edge case as a table, the data model, the exact JSON, the screens and states, and the acceptance tests. [docs/todos.md](docs/todos.md) split the work into phases, each with "Explain it back" questions I answer myself.
2. **Rules for the agent.** [AGENTS.md](AGENTS.md) (with one per app) fixes the architecture, priorities (correct and safe first, then simple, structured, user-friendly, responsive, animated), dependency policy and code style, so every step follows the same conventions.
3. **Small steps, read and run.** The agent (Claude Code) built one phase at a time from the spec. I read each diff, ran it, and committed it myself.
4. **Checked, not trusted.**
   - Tests written from the spec's tables: 26 backend, 61 Flutter.
   - Deliberately breaking the code to prove the tests notice: changing `<` to `<=` in the rule fails 4 tests, ignoring `is_active` fails 2, defaulting a missing `is_highlighted` to green fails the model test, and highlighting every active employee in the row fails the row test.
   - Running the real app against the real API at phone, tablet and desktop sizes, in light and dark mode, and with the server stopped.

**Where I corrected the agent:**

- Its first backend used a DDD layout I don't work with. I had it use the module structure I know from my previous job's Laravel API, then told it not to copy that codebase's weak spots: no models or exceptions outside the module, no global response helpers.
- Its first Flutter app used a clean-DDD layout with hand-written entities and mappers. I had it follow the structure of the production Flutter app I work on, with models built on my own corextra package, which removed most of the model code.
- It first kept Laravel's bare `{"data"}` / `{"message"}` shapes. I asked for the `status` / `message` / `data` envelope I use in production APIs; it built it in one class plus one exception renderer instead of per-controller helpers.
- Its first UI was a grid of cards that felt like a demo. Running it on a real Android tablet, I asked for a production feel: it became a pinned toolbar, a table on wide screens, sorting, a Refresh button and a details sheet.

**What testing and running caught:**

- A leap-day bug: `subYearsNoOverflow` gave the wrong answer when today is 29 February. The spec's leap-day rows exposed it, and the rule now uses `subYears`.
- `device_preview` 3.0.0 doesn't compile for web on this Flutter version. It was removed rather than lose Chrome as a target.
- On a real Android tablet the app timed out: `10.0.2.2` only exists inside the emulator. The fix is `adb reverse` plus `127.0.0.1`, now built into the VS Code configurations.

## Decisions and trade-offs

- **The highlight is computed per request, not stored.** It changes every day by itself; a stored flag would need a scheduled job and could be stale.
- **"More than 5 years" compares dates, not whole years.** Someone at 5 years and 6 months shows `years_of_service: 5` but is highlighted, because they do have more than 5 years.
- **SQLite by default** so the project runs with one command and no database server; MySQL is a `.env` change.
- **One `status` / `message` / `data` envelope** for every response, so clients read a single shape and can show the server's `message` directly. It is built in one place for success and one for errors (Laravel's own 404 / 405 / 500 included), not by helpers sprinkled through controllers.
- **Filter, search and sort run in the app** on the loaded list. Right for 20 rows; with thousands they would move to the API with pagination.
- **The details view reuses the loaded list** instead of calling `GET /api/employees/{id}`: the data is already on screen, so there is no extra request or loading state.
- **No authentication**, as the assignment doesn't ask for it. CORS is open for local development. Both must change before going live: see the checklist below.
- **A rate limit of 60 requests a minute per IP.** Far above what the app uses (one request per load), low enough that a script calling in a loop is slowed down. Request 61 gets a `429` in the usual envelope, and every response carries `X-RateLimit-Remaining`.
- **The app turns a broken response into an error**, never an empty list, and a missing `is_highlighted` reads as "not highlighted", never a false green.

## Before production

This project is set up to run on a laptop. Before putting it on a real server:

- [ ] **Turn debug off:** in the server's `.env`, `APP_ENV=production` and `APP_DEBUG=false` (errors then show the generic message), and run `php artisan key:generate` there.
- [ ] **Add login:** protect the API with Laravel Sanctum (`auth:sanctum` on the routes). The list includes names and emails, so no one should read it without signing in.
- [ ] **Lock CORS to the app's domain:** run `php artisan config:publish cors` and set `allowed_origins` to the web app's real address instead of `*`.
- [ ] **HTTPS only:** serve the API over `https://` and build the app with `API_BASE_URL=https://...`. Android release builds already refuse plain `http://`.
- [ ] **Keep the rate limit counting real clients:** behind a load balancer or proxy, configure trusted proxies in `bootstrap/app.php` so `$request->ip()` is the visitor, not the proxy (otherwise everyone shares one limit). With more than one server, use a shared cache such as Redis so they share the count.
- [ ] **A real database with backups:** MySQL or PostgreSQL instead of the SQLite file. Deploy with `php artisan migrate --force`, never `migrate:fresh --seed` (it deletes every row and loads the demo data).
- [ ] **Install and cache for speed:** `composer install --no-dev --optimize-autoloader`, then `php artisan config:cache` and `php artisan route:cache`.
- [ ] **Watch it:** send errors to a tracker (e.g. Sentry) and run `composer audit` and `flutter pub outdated` regularly.

## What I'd add next

- Authentication (Laravel Sanctum) and roles.
- Create, edit and deactivate employees, with Form Request validation.
- Server-side pagination, search and filters.
- CI on GitHub Actions running both test suites and the analyzers on every push.
- English/Arabic with right-to-left layout.
- Deployment: Docker for the API and a web build of the app.
