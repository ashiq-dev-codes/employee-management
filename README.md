# Employee Management

A **Laravel API** and a **Flutter app** that list every employee and highlight, in green, the ones who are **active** and have **more than 5 years** of service.

Built spec-first with an AI coding agent (Claude Code). The spec is the contract: [docs/spec.md](docs/spec.md).

| Desktop, light | Desktop, dark |
| --- | --- |
| ![Desktop, light mode](docs/screenshots/desktop-light.png) | ![Desktop, dark mode](docs/screenshots/desktop-dark.png) |

| Phone, light | Phone, dark | Server down |
| --- | --- | --- |
| ![Phone, light mode](docs/screenshots/phone-light.png) | ![Phone, dark mode](docs/screenshots/phone-dark.png) | ![Error state with Retry](docs/screenshots/phone-error.png) |

## What it does

- `GET /api/employees` returns every employee with `years_of_service` and `is_highlighted`, worked out on the server for today's date.
- The Flutter app shows them as cards. A highlighted card has a green tint, a green border **and** a "5+ yrs" badge, so the meaning never depends on colour alone.
- Counts (total, active, long service), filter chips, search, pull to refresh, skeleton loading, empty and error states with Retry.
- One column on phones, two on tablets, three on wide screens; light and dark mode; motion that switches off when the OS asks to reduce it.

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
| A real phone on your Wi-Fi | Start the API with `php artisan serve --host=0.0.0.0`, then `flutter run --dart-define=API_BASE_URL=http://<your-computer-ip>:8000/api` |

To see the error state, stop the API and pull to refresh or restart the app; start it again and tap **Retry**.

## Run the tests

```bash
cd backend && php artisan test     # 23 tests: every row of the rule table, the API's JSON and 404s
cd frontend && flutter analyze && flutter test   # 34 tests: model, cubits, card, page flows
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

| Method | Path | Response |
| --- | --- | --- |
| `GET` | `/api/employees` | `200 {"data": [employee, ...]}`, sorted by name |
| `GET` | `/api/employees/{id}` | `200 {"data": employee}`, or `404 {"message": "Employee not found."}` |
| `GET` | `/up` | `200` health check |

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

- **Backend:** Route → Controller → Service → Repository → Model, with interfaces in `Contracts/`, a DTO, an API Resource for the JSON, and the rule in `EmployeeTenurePolicy` (pure: "today" is passed in, so tests use fixed dates). The module owns everything, including its migration, factory, seeder and exception. Details: [backend/AGENTS.md](backend/AGENTS.md).
- **Frontend:** Page → Cubit → Repo → DataSource → Dio. `EmployeeModel` uses `CorextraJsonModel` from my [corextra](https://pub.dev/packages/corextra) package; two cubits (the list request, and the filter + search). Details: [frontend/AGENTS.md](frontend/AGENTS.md).
- **Rules for any agent or developer** working in the repo: [AGENTS.md](AGENTS.md).

## How I used AI

The assignment asked for an AI agent and a spec-driven process. This is how it went.

1. **Spec first.** Before any code, the agent and I wrote [docs/spec.md](docs/spec.md): the rule with every edge case as a table, the data model, the exact JSON, the screens and states, and the acceptance tests. [docs/todos.md](docs/todos.md) split the work into phases, each with "Explain it back" questions I answer myself.
2. **Rules for the agent.** [AGENTS.md](AGENTS.md) (with one per app) fixes the architecture, priorities (correct and safe first, then simple, structured, user-friendly, responsive, animated), dependency policy and code style, so every step follows the same conventions.
3. **Small steps, read and run.** The agent (Claude Code) built one phase at a time from the spec. I read each diff, ran it, and committed it myself.
4. **Checked, not trusted.**
   - Tests written from the spec's tables: 23 backend, 34 Flutter.
   - Deliberately breaking the code to prove the tests notice: changing `<` to `<=` in the rule fails 4 tests, ignoring `is_active` fails 2, defaulting a missing `is_highlighted` to green fails the model test, and recomputing the highlight in the card fails the card test.
   - Running the real app against the real API at phone, tablet and desktop sizes, in light and dark mode, and with the server stopped.

**Where I corrected the agent:**

- Its first backend used a DDD layout I don't work with. I had it use the module structure I know from my previous job's Laravel API, then told it not to copy that codebase's weak spots: no models or exceptions outside the module, no global response helpers.
- Its first Flutter app used a clean-DDD layout with hand-written entities and mappers. I had it follow the structure of the production Flutter app I work on, with models built on my own corextra package, which removed most of the model code.

**What testing and running caught:**

- A leap-day bug: `subYearsNoOverflow` gave the wrong answer when today is 29 February. The spec's leap-day rows exposed it, and the rule now uses `subYears`.
- `device_preview` 3.0.0 doesn't compile for web on this Flutter version. It was removed rather than lose Chrome as a target.

## Decisions and trade-offs

- **The highlight is computed per request, not stored.** It changes every day by itself; a stored flag would need a scheduled job and could be stale.
- **"More than 5 years" compares dates, not whole years.** Someone at 5 years and 6 months shows `years_of_service: 5` but is highlighted, because they do have more than 5 years.
- **SQLite by default** so the project runs with one command and no database server; MySQL is a `.env` change.
- **Laravel's own JSON shapes** (`{"data"}`, `{"message"}`) instead of a custom envelope: less code, and every Laravel developer knows them.
- **Filter and search run in the app** on the loaded list. Right for 20 rows; with thousands they would move to the API with pagination.
- **No authentication**, as the assignment doesn't ask for it. CORS is open for local development.
- **The app turns a broken response into an error**, never an empty list, and a missing `is_highlighted` reads as "not highlighted", never a false green.

## What I'd add next

- Authentication (Laravel Sanctum) and roles.
- Create, edit and deactivate employees, with Form Request validation.
- Server-side pagination, search and filters.
- CI on GitHub Actions running both test suites and the analyzers on every push.
- An employee details page, and English/Arabic with right-to-left layout.
- Deployment: Docker for the API and a web build of the app.
