# Employee Management — Specification

Status: **v1, agreed before coding.** Every behaviour change updates this file first, then the code.

## 1. Goal

A small full-stack app that lists every employee and highlights, in green, the ones who are **active** and have **more than 5 years of service**.

- Backend: PHP / Laravel REST API
- Frontend: Flutter app
- Database: SQLite (default), MySQL supported through `.env`

## 2. Business rule (the core of the exercise)

An employee is **highlighted** when both are true:

1. `is_active` is `true`
2. service is **more than** 5 full years: `joining_date < today − 5 years`

| Case | Highlighted? |
| --- | --- |
| Active, joined 7 years ago | Yes |
| Active, joined exactly 5 years ago today | **No** (exactly 5 is not *more than* 5) |
| Active, joined 5 years + 1 day ago | Yes |
| Active, joined 2 years ago | No |
| Inactive, joined 10 years ago | No |
| Joining date in the future (data error) | No |

Decisions:

- **The backend owns the rule.** `EmployeeTenurePolicy` computes `is_highlighted` and `years_of_service`, so the rule lives in one place and is unit-tested once. Flutter only renders it.
- **"Today" is the server's date** (app timezone, `config/app.php`). The policy takes "today" as an argument; feature tests freeze it with `travelTo()`.
- **Leap years:** Carbon's `subYears(5)` handles 29 Feb (joining 29 Feb 2020 → highlighted from 1 Mar 2025, not on 28 Feb 2025).

## 3. Data model

Table `employees`:

| Column | Type | Notes |
| --- | --- | --- |
| `id` | bigint PK | |
| `employee_code` | string, unique | e.g. `EMP-0001` |
| `name` | string | |
| `email` | string, unique | |
| `designation` | string | e.g. "Senior Stylist" |
| `department` | string | e.g. "Operations" |
| `joining_date` | date | |
| `is_active` | boolean, default `true` | |
| `created_at` / `updated_at` | timestamps | |

Seed data: about 20 employees that cover **every row of the table in section 2**, including the exact-5-years and 5-years-plus-one-day edge cases (seeded relative to today so they stay correct whenever a reviewer runs it).

## 4. API

Base path: `/api`. JSON only. No auth (out of scope for the exercise, noted in the README).

Every response uses one envelope, so the app reads a single shape:

- Success: `{"status": true, "message": "Employees retrieved successfully.", "data": ...}`
- Error: `{"status": false, "message": "Employee not found.", "data": null}` with the matching HTTP status. A validation error (`422`) adds `"errors": {"field": ["..."]}`.

The HTTP status code stays the source of truth; `status` repeats it as a flag for clients that prefer one. The envelope is built in exactly two places: `App\Http\Responses\ApiResponse` for success, and one exception renderer in `bootstrap/app.php` for **every** error, Laravel's own included (unknown route `404`, `405`, `422`, `500`). No controller formats JSON or catches exceptions.

### `GET /api/employees`

Returns all employees, sorted by `name` ascending.

```json
{
  "status": true,
  "message": "Employees retrieved successfully.",
  "data": [
    {
      "id": 1,
      "employee_code": "EMP-0001",
      "name": "Asha Rao",
      "email": "asha.rao@example.com",
      "designation": "Senior Stylist",
      "department": "Operations",
      "joining_date": "2018-04-12",
      "is_active": true,
      "years_of_service": 8,
      "is_highlighted": true
    }
  ]
}
```

- `years_of_service`: whole completed years (integer, `0` for a future date).
- `is_highlighted`: the rule in section 2.

### `GET /api/employees/{id}` *(nice to have)*

The envelope with one employee in `data` (message "Employee retrieved successfully."). Unknown id → `404 {"status": false, "message": "Employee not found.", "data": null}`; a non-numeric id or unknown route → `404` in the same envelope.

### Rate limit

Each client (by IP address) may make **60 requests a minute** to `/api/employees*`. Request 61 inside the same minute gets `429 {"status": false, "message": "Too Many Attempts.", "data": null}` with a `Retry-After` header (seconds until the next allowed request); the count starts again a minute later. The limit is `EmployeeServiceProvider::REQUESTS_PER_MINUTE`, far above what the app needs (one request per load or refresh).

Errors never leak a stack trace or internal class names. An unexpected error is `500` with "Something went wrong on our side. Please try again." when `APP_DEBUG=false`.

## 5. Flutter app

One screen, **Employees**, plus an employee details sheet. Material 3, light and dark mode (following the device by default, switchable in the app), the look of a production HR tool: calm surfaces, one accent colour, the green kept for the highlight.

**Content**

- **App bar:** fixed at the top in every state, so Sort, Refresh and Theme are always in reach: the "Employees" title, a **Sort** menu (Name A–Z · Longest service · Newest first), a **Refresh** button (pull to refresh is not obvious on desktop and web) and a **Theme** menu.
- **Theme menu:** System (the default: follows the device's light or dark setting, live) · Light · Dark, with the current choice ticked. Its icon shows the choice (monitor, sun, moon). The whole app cross-fades to the new colours. The choice is saved on the device and used from the first frame of the next launch; a missing or unknown saved value means System.
- **Overview:** three stat cards: Total, Active (with "% of team") and Long service (with "% of active"). Counted from the API fields, not recomputed.
- **Toolbar, pinned while scrolling:** **search** by name, designation or department, and **filter chips** with counts: All · Long service · Active · Inactive. Search, filter and sort are client-side on the loaded list.
- **Results line:** "Showing 8 of 20" and the legend: "5+ yrs" badge = active with more than 5 years of service.
- **The list:**
  - *Wide screens (≥ 1024 px):* a table: Employee (avatar, name, email) · Role (designation, department) · Joined · Service · Status. Rows react to hover.
  - *Phones and tablets:* compact rows: avatar, name, designation · department, joined date and years of service, status chip; two columns from 768 px.
- **Highlighted employee:** green tint, a green accent bar on the leading edge **and** a "5+ yrs" badge with an icon, so the meaning isn't carried by colour alone.
- **Details:** tapping an employee opens a bottom sheet on phones, a dialog on wide screens: avatar, name, designation, status, badge, then employee ID, email (with **Copy**), department, joining date and service. A highlighted employee gets a short line explaining why. Built from the loaded list, no extra request.

**States:**

- *Loading:* a skeleton of the real layout with a **shimmer**: a soft light band sweeping across the grey shapes (static when the OS asks to reduce motion).
- *Error:* "Couldn't load employees", an icon and a message that match the cause, and **Retry**:

  | Cause | Icon | Message |
  | --- | --- | --- |
  | Server not running, or no network | Wi-Fi off | Check your internet connection and that the server is running, then try again. |
  | Server too slow (timeout) | timer | The server is taking too long to answer. Try again in a moment. |
  | `429` rate limit | hourglass | Too many requests in a short time. Wait a minute, then try again. |
  | Any other error response | server | The server's own `message` (e.g. "Something went wrong on our side. Please try again."), or a generic line if it sent none |
  | A body the app can't read | file warning | The server sent data the app could not read. |
  | Anything else | warning | Something went wrong. Please try again. |

  Raw exception text is never shown. A failed **refresh** keeps the list on screen and shows the same message in a snackbar.
- *Empty:* "No employees yet" ("Employees will appear here once they're added.") with a **Refresh** button; or "No matches" naming the search ("Nothing matches "xyz" in Inactive.") with **Clear filters**.

**Responsive:** content capped at a readable max width and centred; works from a small phone to a wide desktop window, portrait and landscape. Survives 200% text scale.

**Motion:** staggered fade-and-slide entrance for rows, counts that count up, animated transitions between states, hover and press feedback, 150–350 ms. Turned off when the OS asks to reduce motion.

**Config:** API base URL from `--dart-define=API_BASE_URL=...`; without it, `http://127.0.0.1:8000/api`, or `http://10.0.2.2:8000/api` on Android (the emulator's address for the host computer).

**Stack and structure:** the zero_40_flutter feature structure, feature-first. `flutter_bloc` (Cubit), `get_it`, `dio`, `corextra` (models, state equality, breakpoints, motion), `lucide_icons_flutter`. Full folder tree and rules in [frontend/AGENTS.md](../frontend/AGENTS.md).

```text
lib/
├── core/model/employee/employee_model.dart   # EmployeeModel with CorextraJsonModel
├── feature/theme/     # ThemeRepo (saved on the device), ThemeCubit (System · Light · Dark), the app bar's ThemeMenu
└── feature/employee/
    ├── domain/        # EmployeeDataSource, EmployeeRepo (abstract classes)
    ├── data/          # EmployeeDataSourceImpl (Dio `api`), EmployeeRepoImpl
    └── presentation/  # EmployeeListCubit (load, refresh), EmployeeFilterCubit (chip, search, sort), page, widget/
```

## 6. Backend structure

API-only Laravel with **self-contained modules**: everything the feature owns lives in `app/Modules/Employee/`, including its migration, factory, seeder and exception. Same layering as the epic_api backend (controllers → services → repositories, interfaces in `Contracts/`), without global helpers or code scattered across `app/`. The one piece shared by every module, the response envelope, is a single class in `app/Http/Responses/`. Full folder tree and rules in [backend/AGENTS.md](../backend/AGENTS.md).

| Folder | Classes |
| --- | --- |
| `Controllers/` | `EmployeeController` (`index`, `show`): one line each, returns `ApiResponse::success(...)` with a Resource |
| `Services/` | `EmployeeService` (builds DTOs for today), `EmployeeTenurePolicy` (the section 2 rule), both behind interfaces in `Services/Contracts/` |
| `Repositories/` | `EmployeeRepository` (queries) behind `Repositories/Contracts/EmployeeRepositoryInterface` |
| `Models/`, `DTO/` | `Employee` (Eloquent), `EmployeeDTO` (model + years + highlight) |
| `Resources/`, `Exceptions/` | `EmployeeResource` (section 4 keys), `EmployeeNotFoundException` (a 404 the shared renderer formats) |
| `Database/` | migration, `EmployeeFactory`, `EmployeeSeeder` |
| `Routes/`, `Providers/` | `api.php`, `EmployeeServiceProvider` (bindings + loads routes and migrations) |

## 7. Tests (acceptance)

Backend (PHPUnit):

- [x] Unit: every row of the section 2 table against `EmployeeTenurePolicy`, with fixed dates (incl. 29 Feb both ways).
- [x] Feature: `GET /api/employees` returns 200 in the envelope, all employees, sorted by name, exact JSON keys of section 4 (time frozen).
- [x] Feature: `GET /api/employees/{id}` returns the envelope with `status: false` and a `404` for an unknown id; unknown routes and wrong methods use the same envelope.
- [x] Feature: request 61 in a minute from one client gets `429` in the envelope with `Retry-After`; a minute later requests are allowed again.

Flutter:

- [x] `EmployeeModel.fromJson` reads the API shape; loose types convert, missing values never crash or turn a card green.
- [x] Cubits (fake repo): loading → success, loading → failure, Retry, refresh keeps the list on failure; filter, search and sort.
- [x] The envelope: `data` is read from a success body; a body without a list under `data` is an error, never an empty list; the server's `message` is what an error shows.
- [x] Widget: a highlighted employee shows the badge and green accent; a non-highlighted one doesn't; error → Retry → list; filter, no matches, clear filters, empty list; tapping an employee opens the details.
- [x] Widget: at 200% text the list and the details fit, without overflow, on a phone, a tablet and a desktop width.
- [x] States: every error cause above gives its message (the backend's own message when it sent one, never raw exception text); a `429` on load shows the wait message and Retry; "No employees yet" has a Refresh button that loads the list; "No matches" names the search.
- [x] Theme: the saved choice is read back (missing or unknown → System) and a new choice is saved; the cubit starts from the saved choice and switches; picking Dark in the menu turns the app dark and ticks Dark.

## 8. Out of scope

Auth, create/edit/delete, server-side pagination and search, deployment. Listed in the README as "what I'd add next".

## 9. Optional bonus (only if the core is submitted with time to spare)

The job description stresses AI agents. A small, clearly separated bonus would be an **"Ask about the team"** endpoint: an LLM with one tool (`list_employees`) that answers questions like "who is eligible for the long-service award?". Keep it behind a flag so the core app runs with no API key.
