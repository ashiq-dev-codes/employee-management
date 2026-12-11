# Employee Management

A small but complete employee system: a **Laravel API** and a **Flutter app** where an **admin signs in**, sees a **dashboard** of the team, and **adds, edits and deletes** employees. Employees who are **active** and have **more than 5 years** of service are highlighted in green.

| Dashboard (desktop) | Dashboard, dark |
| --- | --- |
| ![Dashboard on desktop: stat cards, department bars, long service, recent joiners](docs/screenshots/desktop-dashboard.png) | ![The dashboard in dark mode](docs/screenshots/desktop-dashboard-dark.png) |

| Employees | Edit an employee | Delete, confirmed first |
| --- | --- | --- |
| ![Employees table with long-service rows in green](docs/screenshots/desktop-employees.png) | ![The edit form as a dialog](docs/screenshots/desktop-form.png) | ![Delete confirmation](docs/screenshots/desktop-delete.png) |

| Sign in (phone) | Dashboard | Employees | Details | Add (full screen) |
| --- | --- | --- | --- | --- |
| ![Login on a phone](docs/screenshots/login-phone.png) | ![Dashboard on a phone with the bottom bar](docs/screenshots/phone-dashboard.png) | ![Employee list on a phone](docs/screenshots/phone-employees.png) | ![Employee details with Edit and Delete](docs/screenshots/phone-details.png) | ![The add form as a full page](docs/screenshots/phone-form.png) |

| Dashboard, dark | Employees, dark | Server unreachable | Sign in (wide) |
| --- | --- | --- | --- |
| ![Phone dashboard in dark mode](docs/screenshots/phone-dashboard-dark.png) | ![Phone employee list in dark mode](docs/screenshots/phone-employees-dark.png) | ![Splash explaining the server can't be reached, with Retry](docs/screenshots/phone-error.png) | ![Login with the brand panel on a wide window](docs/screenshots/login-wide.png) |

## What it does

- **Sign in, admins only.** A splash screen checks the saved token with the API and signs straight in; otherwise the login page. Wrong credentials show under the email; an employee's account gets "Only admins can use this app."; an expired token returns to login with a note saying why.
- **Dashboard** (the home page): a greeting, four stat cards (total, active, long service, inactive), department bars with the long-service part in green, the longest-serving employees with **View all**, and recent joiners.
- **Employees:** a **table** on wide screens and **compact rows** on phones and tablets, a pinned search-and-filter toolbar, sort (name, longest service, newest), Refresh and pull to refresh. Tap anyone for their details.
- **Add, edit, delete:** a form (a dialog on wide screens, a full page on phones) checked as you type and again by the server, whose `422` messages appear under the right field; department suggestions; a date picker; "Discard changes?" before losing edits; delete asks first. The list updates in place from the server's answer.
- **One app, three shapes:** a bottom bar on phones, an icon rail on tablets, a sidebar with the account on desktops, chosen by window width.
- A highlighted employee has a green tint, a green border, a green bar on the leading edge **and** a "5+ yrs" badge, so the meaning never depends on colour alone.
- A shimmering skeleton while loading; error screens that say what went wrong (offline, too slow, too many requests, server error) with Retry; empty states with a way out.
- Light and dark mode (System by default, or pick one; the choice is saved), and motion that switches off when the OS asks to reduce it.

**Demo admin:** `admin@example.com` / `password` (seeded for local use only; see [Before production](#before-production)). Debug builds of the app open Login with it already filled in.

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

`composer setup` installs packages, creates `.env`, generates the app key, creates the SQLite file, then migrates and seeds the demo admin and 20 employees whose dates are relative to today, so every edge case of the rule is always on screen. `composer dev` serves the API on `http://127.0.0.1:8000`.

Check it (every employee route needs an admin's token):

```bash
TOKEN=$(curl -s -X POST http://127.0.0.1:8000/api/auth/login -H 'Accept: application/json' \
  -d email=admin@example.com -d password=password | php -r 'echo json_decode(stream_get_contents(STDIN))->data->token;')
curl -H "Authorization: Bearer $TOKEN" http://127.0.0.1:8000/api/employees
```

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

Sign in with the demo admin. To see the error states, stop the API and tap **Refresh** or restart the app; start it again and tap **Retry**.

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

Four layers, fastest first ([spec §7](docs/spec.md#7-tests-acceptance)), with one script:

```bash
scripts/test.sh            # everything: unit and API tests of both apps, then the automated run
scripts/test.sh unit       # backend PHPUnit; Flutter analyze and test (about 10 seconds)
scripts/test.sh e2e        # the whole app on macOS against a real API (about a minute after the first build)
scripts/test.sh e2e chrome # …or on another device from `flutter devices`
```

| Layer | Backend | Flutter |
| --- | --- | --- |
| **Unit: logic** (no database, network or screen) | `tests/Unit`: the 5-year rule table, `EmployeeService` and `AuthService` with in-memory repositories, `ApiResponse`'s error mapping | `test/`: models, cubits, validators, error messages, display text, token storage |
| **Unit: API** | `tests/Feature`: every endpoint over Laravel's HTTP kernel and an in-memory database: sign-in and roles, 401 / 403 on every route, add / edit / delete, every validation rule, 404 / 405 / 429 / 500, the data migration | `test/`: each API call against a fake HTTP server (method, path, body, envelope), the token header and expiry |
| **Widget** | | `test/`: login, shell sizes, dashboard, list, add / edit / delete, filters, 200% text at three widths |
| **Automated (end-to-end)** | | `integration_test/`: the real app against `php artisan serve` on its own freshly seeded SQLite file: sign in, a restart that stays signed in, add → duplicate email → edit to ten years (now green, by the server) → inactive → delete, and the phone layout |

Counts: 126 backend tests, 142 Flutter tests, 4 automated journeys.

The automated run never touches your development database: it builds `backend/database/e2e.sqlite`, serves it on port 8001, and deletes it afterwards.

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

Everything except login needs `Authorization: Bearer <token>` from an **admin**: no or expired token → `401` "Unauthenticated.", an employee's token → `403` "Only admins can use this app.".

| Method | Path | Response |
| --- | --- | --- |
| `POST` | `/api/auth/login` | `200`, `data`: `token`, `token_type`, `expires_at` (7 days), `user`; wrong email or password → `422` under `email`; 5 tries a minute |
| `GET` | `/api/auth/me` | `200`, `data`: the signed-in user (the splash screen's check) |
| `POST` | `/api/auth/logout` | `200`, revokes this token |
| `GET` | `/api/employees` | `200`, `data`: every employee, sorted by name |
| `GET` | `/api/employees/{id}` | `200`, `data`: one employee; `404` "Employee not found." |
| `POST` | `/api/employees` | `201`, `data`: the new employee (its user is created too); `422` with a message per field |
| `PUT` | `/api/employees/{id}` | `200`, `data`: the updated employee; `404` / `422` |
| `DELETE` | `/api/employees/{id}` | `200`, removes the employee and their user; `404` |
| any | unknown route or method | `404` / `405` in the same envelope |
| any | `/api/employees*`, request 61 in a minute | `429` "Too Many Attempts." with `Retry-After` (60 a minute per signed-in user) |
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
├── backend/     Laravel 13, API only: self-contained modules app/Modules/Auth/ and app/Modules/Employee/
└── frontend/    Flutter: lib/feature/{auth,home,employee,theme}/, models in lib/core/model/
```

- **Backend:** Route → `auth:sanctum` → `admin` → throttle → Form Request → Controller → Service → Repository → Model, with interfaces in `Contracts/`, DTOs, API Resources, and the rule in `EmployeeTenurePolicy` (pure: "today" is passed in, so tests use fixed dates). Two modules, each owning its migrations, factory, seeder and exceptions: **Auth** (users, roles, Sanctum tokens) and **Employee**, which depends on Auth and never the reverse. The envelope is one class, `app/Http/Responses/ApiResponse.php`: controllers call `ApiResponse::success(...)`, and one exception renderer in `bootstrap/app.php` turns every error into the same shape, so no controller has a try/catch. Details: [backend/AGENTS.md](backend/AGENTS.md).
- **Frontend:** Page → Cubit → Repo → DataSource → Dio. Models use `CorextraJsonModel` from my [corextra](https://pub.dev/packages/corextra) package. The sign-in state (`AuthCubit`) decides the screen (Splash, Login or Home) with no router; the token lives in the device's secure storage (`flutter_secure_storage`) and an interceptor sends it and ends the session on a `401`. Details: [frontend/AGENTS.md](frontend/AGENTS.md).
- **Rules for any agent or developer** working in the repo: [AGENTS.md](AGENTS.md).

## How I used AI

The assignment asked for an AI agent and a spec-driven process. This is how it went.

1. **Spec first.** Before any code, the agent and I wrote [docs/spec.md](docs/spec.md): the rule with every edge case as a table, the data model, the exact JSON, the screens and states, and the acceptance tests. [docs/todos.md](docs/todos.md) split the work into phases, each with "Explain it back" questions I answer myself.
2. **Rules for the agent.** [AGENTS.md](AGENTS.md) (with one per app) fixes the architecture, priorities (correct and safe first, then simple, structured, user-friendly, responsive, animated), dependency policy and code style, so every step follows the same conventions.
3. **Small steps, read and run.** The agent (Claude Code) built one phase at a time from the spec. I read each diff, ran it, and committed it myself.
4. **Checked, not trusted.**
   - Tests written from the spec's tables: 102 backend, 115 Flutter.
   - Deliberately breaking the code to prove the tests notice: changing `<` to `<=` in the rule fails 4 tests, ignoring `is_active` fails 2, defaulting a missing `is_highlighted` to green fails the model test, and highlighting every active employee in the row fails the row test.
   - Running the real app against the real API at phone, tablet and desktop sizes, in light and dark mode, and with the server stopped.

**Where I corrected the agent:**

- Its first backend used a DDD layout I don't work with. I had it use the module structure I know from my previous job's Laravel API, then told it not to copy that codebase's weak spots: no models or exceptions outside the module, no global response helpers.
- Its first Flutter app used a clean-DDD layout with hand-written entities and mappers. I had it follow the structure of the production Flutter app I work on, with models built on my own corextra package, which removed most of the model code.
- It first kept Laravel's bare `{"data"}` / `{"message"}` shapes. I asked for the `status` / `message` / `data` envelope I use in production APIs; it built it in one class plus one exception renderer instead of per-controller helpers.
- Its first UI was a grid of cards that felt like a demo. Running it on a real Android tablet, I asked for a production feel: it became a pinned toolbar, a table on wide screens, sorting, a Refresh button and a details sheet.
- A read-only list felt too thin for the role, so I widened the scope to a complete admin system: sign-in with roles, splash auto-login, add / edit / delete, and a dashboard on wide screens. The spec was rewritten first (v2), then the backend (delegated to a second agent working from the spec) and the app were built against it.

**What testing and running caught:**

- A leap-day bug: `subYearsNoOverflow` gave the wrong answer when today is 29 February. The spec's leap-day rows exposed it, and the rule now uses `subYears`.
- `device_preview` 3.0.0 doesn't compile for web on this Flutter version. It was removed rather than lose Chrome as a target.
- On a real Android tablet the app timed out: `10.0.2.2` only exists inside the emulator. The fix is `adb reverse` plus `127.0.0.1`, now built into the VS Code configurations.
- In v2, tests and runs in Chrome caught five bugs before they shipped: **the table's ⋮ menu opened the details instead** (the row's full-size tap layer sat on top of it; the widget test had passed by accident, because the details also have Edit and Delete); **Sign out did nothing** (a menu item with a `null` value counts as "menu closed"); the **department bars were empty** (a bare coloured box inside a `Stack` is 0 px tall); the login **brand panel overflowed at 200% text** on a short window; and a failed refresh's **"Unauthenticated." snackbar followed the user onto the login screen**.

## Decisions and trade-offs

- **The highlight is computed per request, not stored.** It changes every day by itself; a stored flag would need a scheduled job and could be stale.
- **"More than 5 years" compares dates, not whole years.** Someone at 5 years and 6 months shows `years_of_service: 5` but is highlighted, because they do have more than 5 years.
- **SQLite by default** so the project runs with one command and no database server; MySQL is a `.env` change.
- **One `status` / `message` / `data` envelope** for every response, so clients read a single shape and can show the server's `message` directly. It is built in one place for success and one for errors (Laravel's own 404 / 405 / 500 included), not by helpers sprinkled through controllers.
- **Filter, search and sort run in the app** on the loaded list. Right for 20 rows; with thousands they would move to the API with pagination.
- **The details view reuses the loaded list** instead of calling `GET /api/employees/{id}`: the data is already on screen, so there is no extra request or loading state.
- **Two tables, `users` and `employees`.** A user is *who can sign in* (name, email, password, role); an employee is *the HR record* (code, designation, department, joining date, active). Every employee has a user (with no password, so they can't sign in yet), and an admin is a user with no employee record. Keeping them apart means login code never touches HR data, an admin needn't be fake-employed, and giving employees a self-service login later is a password away, with no migration. They are written together in one transaction, and deleting a user cascades to the employee.
- **Bearer tokens (Sanctum), not cookies.** One mechanism for the phone, desktop and web builds. Tokens are stored hashed on the server, expire after 7 days and are revoked on sign-out. The app keeps its token in the platform's secure storage (Keychain, Android Keystore).
- **Admins only, checked on the server.** The `admin` middleware runs on every route; the app hiding screens is a convenience, not the protection. Unknown email and wrong password get the same `422`, and both run one password check, so response time doesn't reveal which emails exist.
- **Rate limits:** 60 requests a minute per signed-in user on employees (far above what the app uses), and 5 login attempts a minute per email + IP. Request 61 gets a `429` in the usual envelope with `Retry-After`.
- **The list updates in place after add, edit and delete** from the server's answer, instead of reloading everything; the server's employee (with its computed highlight) is what's shown.
- **CORS is open for local development.** It must be locked down before going live: see the checklist below.
- **The app turns a broken response into an error**, never an empty list, and a missing `is_highlighted` reads as "not highlighted", never a false green.

## Before production

This project is set up to run on a laptop. Before putting it on a real server:

- [ ] **Turn debug off:** in the server's `.env`, `APP_ENV=production` and `APP_DEBUG=false` (errors then show the generic message), and run `php artisan key:generate` there.
- [ ] **Replace the demo admin:** don't run the seeders on a server. Create the first admin with a strong password (e.g. `php artisan tinker`) and remove `admin@example.com`.
- [ ] **Lock CORS to the app's domain:** run `php artisan config:publish cors` and set `allowed_origins` to the web app's real address instead of `*`.
- [ ] **HTTPS only:** serve the API over `https://` and build the app with `API_BASE_URL=https://...`. Android release builds already refuse plain `http://`.
- [ ] **Keep the rate limit counting real clients:** behind a load balancer or proxy, configure trusted proxies in `bootstrap/app.php` so `$request->ip()` is the visitor, not the proxy (otherwise everyone shares one limit). With more than one server, use a shared cache such as Redis so they share the count.
- [ ] **A real database with backups:** MySQL or PostgreSQL instead of the SQLite file. Deploy with `php artisan migrate --force`, never `migrate:fresh --seed` (it deletes every row and loads the demo data).
- [ ] **Install and cache for speed:** `composer install --no-dev --optimize-autoloader`, then `php artisan config:cache` and `php artisan route:cache`.
- [ ] **Watch it:** send errors to a tracker (e.g. Sentry) and run `composer audit` and `flutter pub outdated` regularly.

## What I'd add next

- Password reset and an admin-management screen (invite admins, change roles).
- Employee self-service: employees set a password and see their own record (the data model already allows it).
- An audit log of who changed what.
- Server-side pagination, search and filters.
- CI on GitHub Actions running both test suites and the analyzers on every push.
- English/Arabic with right-to-left layout.
- Deployment: Docker for the API and a web build of the app.
