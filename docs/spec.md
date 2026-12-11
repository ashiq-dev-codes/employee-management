# Employee Management — Specification

Status: **v2: admin sign-in and employee management, agreed before coding.** v1 was the read-only list. Every behaviour change updates this file first, then the code.

## 1. Goal

A small, complete employee management system. An **admin** signs in and manages the team: add, edit, deactivate and delete employees. Every employee is listed, and the ones who are **active** and have **more than 5 years of service** are highlighted in green.

- Backend: PHP / Laravel REST API, token auth with Laravel Sanctum
- Frontend: Flutter app (iOS, Android, macOS, web): a dashboard on wide screens, a mobile layout on phones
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

Two tables with one job each: **`users` is who can sign in, `employees` is the HR record.** Every employee has a user (role `employee`); an admin is a user with no employee record.

Table `users`:

| Column | Type | Notes |
| --- | --- | --- |
| `id` | bigint PK | |
| `name` | string | |
| `email` | string, unique | stored lower-case |
| `password` | string, nullable | bcrypt hash. `null` = can't sign in (every employee today) |
| `role` | string, indexed | `admin` or `employee` |
| `created_at` / `updated_at` | timestamps | |

Table `employees`:

| Column | Type | Notes |
| --- | --- | --- |
| `id` | bigint PK | |
| `user_id` | FK → `users.id`, unique | deleting the user deletes the employee |
| `employee_code` | string, unique | `EMP-` + id padded to 4 digits (`EMP-0021`), set by the server, never edited |
| `designation` | string | e.g. "Senior Stylist" |
| `department` | string, indexed | e.g. "Operations" |
| `joining_date` | date | |
| `is_active` | boolean, default `true` | |
| `created_at` / `updated_at` | timestamps | |

An employee's `name` and `email` are read from its user, so they exist once.

Table `personal_access_tokens` (Sanctum): one row per sign-in; only a SHA-256 hash of the token is stored. Tokens expire after **7 days**.

**Why two tables and not one `users` table with every column:** sign-in and HR data change for different reasons. With one table every admin would carry empty HR columns and every employee an empty password; with two, the employee list never touches passwords, an admin doesn't have to be an employee, and an employee self-service app later only means giving that employee's user a password.

**Moving v1 data:** a migration creates a user (role `employee`) for every existing employee from its `name` and `email`, links it, then drops those two columns. It is reversible.

Seed data:

- One admin: `admin@example.com` / `password`. **Demo only**, documented in the README; change it before production. Debug builds of the app prefill Login with it; release builds don't.
- About 20 employees, each with its user, covering **every row of the table in section 2**, including the exact-5-years and 5-years-plus-one-day edge cases (dates relative to today, so they stay correct whenever a reviewer runs it).

## 4. API

Base path: `/api`. JSON only.

Every response uses one envelope, so the app reads a single shape:

- Success: `{"status": true, "message": "Employees retrieved successfully.", "data": ...}`
- Error: `{"status": false, "message": "Employee not found.", "data": null}` with the matching HTTP status. A validation error (`422`) adds `"errors": {"field": ["..."]}`.

The HTTP status code stays the source of truth; `status` repeats it as a flag for clients that prefer one. The envelope is built in exactly two places: `App\Http\Responses\ApiResponse` for success, and one exception renderer in `bootstrap/app.php` for **every** error, Laravel's own included. No controller formats JSON or catches exceptions.

### Authentication

Laravel Sanctum **API tokens**. The app sends `Authorization: Bearer <token>` on every request. Everything except `POST /api/auth/login` needs a valid, unexpired token **of an admin**.

| Status | When | Message |
| --- | --- | --- |
| `401` | no token, unknown, revoked or expired token | "Unauthenticated." |
| `403` | a valid token of a non-admin | "Only admins can use this app." |
| `422` | invalid input | "The given data was invalid." style message + `errors` |
| `404` / `405` | unknown id or route / wrong method | status text, or "Employee not found." |
| `429` | rate limit (below) | "Too Many Attempts." + `Retry-After` |
| `500` | anything unexpected | "Something went wrong on our side. Please try again." (when `APP_DEBUG=false`) |

### `POST /api/auth/login`

Body: `{"email": "admin@example.com", "password": "password"}`. Any other field is ignored.

`200`, message "Signed in successfully.":

```json
{
  "token": "1|q8V...",
  "token_type": "Bearer",
  "expires_at": "2026-12-17T10:00:00+00:00",
  "user": { "id": 1, "name": "Admin", "email": "admin@example.com", "role": "admin" }
}
```

- Unknown email **or** wrong password → `422` with `errors.email: ["These credentials do not match our records."]`. The same message for both, so the API never reveals which emails exist. A user with no password (every employee) can't sign in.
- Right password but not an admin → `403` "Only admins can use this app."
- Missing or badly formed email / missing password → `422` with field errors.
- **5 attempts a minute** per email + IP → `429`.

### `GET /api/auth/me`

The signed-in user, `200`, message "User retrieved successfully.", `data`: `{"id", "name", "email", "role"}`. The app calls it on launch to check a saved token.

### `POST /api/auth/logout`

Revokes the token used for this request. `200`, message "Signed out successfully.", `data: null`.

### `GET /api/employees`

One page of employees. Search, filter and sort happen on the server, so they always cover everyone, not only the pages the app has loaded.

| Query | Default | Allowed |
| --- | --- | --- |
| `page` | `1` | a whole number ≥ 1 (past the last page: an empty `data`) |
| `per_page` | `20` | 1–100 |
| `search` | none | up to 100 characters; matches name, email, designation, department or employee code (case-insensitive) |
| `filter` | `all` | `all` · `long_service` (the section 2 rule) · `active` · `inactive` |
| `sort` | `name` | `name` (A–Z) · `longest_service` (earliest joining date first) · `newest` (latest first); ties by name |

A bad value → `422` with the field error ("Choose a valid filter.", "per_page must be between 1 and 100.", …).

```json
{
  "status": true,
  "message": "Employees retrieved successfully.",
  "meta": { "current_page": 1, "per_page": 20, "total": 134, "last_page": 7 },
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
- `meta` sits next to `data` only on paged lists; `data` stays a list.

### `GET /api/employees/summary`

Everything the Dashboard and the filter chips need, in one request, for all employees. `200`, message "Summary retrieved successfully.":

```json
{
  "total": 134, "active": 120, "inactive": 14, "long_service": 31,
  "departments": [{ "name": "Engineering", "total": 52, "long_service": 12 }],
  "long_service_employees": [ /* up to 5 employees, longest service first */ ],
  "recent_joiners": [ /* up to 5 employees, latest joining date first */ ]
}
```

`long_service` counts the section 2 rule; departments are sorted by head count, then name. The employees use the shape above.

### `GET /api/employees/{id}`

The envelope with one employee in `data` (message "Employee retrieved successfully."). Unknown id → `404 {"status": false, "message": "Employee not found.", "data": null}`; a non-numeric id or unknown route → `404` in the same envelope.

### `POST /api/employees`

Adds an employee and its user (role `employee`, no password) in **one transaction**. Body:

```json
{ "name": "Lina Haddad", "email": "lina.haddad@example.com", "designation": "Product Designer",
  "department": "Product", "joining_date": "2026-12-10", "is_active": true }
```

`201`, message "Employee added successfully.", `data`: the new employee in the shape above (with its generated `employee_code`, `years_of_service` and `is_highlighted`).

### `PUT /api/employees/{id}`

Replaces the same six fields (employee and user, in one transaction). `200`, message "Employee updated successfully.", `data`: the employee. Unknown id → `404`.

### `DELETE /api/employees/{id}`

Deletes the employee **and its user**. `200`, message "Employee deleted successfully.", `data: null`. Unknown id → `404`. Admins have no employee record, so they can't be deleted through this endpoint.

### Validation (create and update)

| Field | Rule | Message when it fails |
| --- | --- | --- |
| `name` | required, text, 2–100 characters after trimming | "Enter a name." / "The name must be between 2 and 100 characters." |
| `email` | required, a valid email, max 255, unique among **all users** (ignoring this employee's own user on update) | "Enter an email address." / "Enter a valid email address." / "This email is already in use." |
| `designation` | required, text, max 100 | "Enter a designation." |
| `department` | required, text, max 100 | "Enter a department." |
| `joining_date` | required, `YYYY-MM-DD`, from `1950-01-01` to one year from today (a future date is allowed: someone who joins next month) | "Enter a joining date." / "Enter a date between 1 Jan 1950 and one year from today." |
| `is_active` | required, boolean | "Choose whether the employee is active." |

Text is trimmed and `email` lower-cased before it is checked and saved. Other fields in the body are ignored.

### API docs (Swagger / OpenAPI)

Generated from the code by **Scramble** (routes, Form Request rules, Resources), so they can't drift from the API: an interactive page at `/docs/api` (try any endpoint with a Bearer token) and the OpenAPI 3.1 file at `/docs/api.json`. Open in local development only (`APP_ENV=local`); closed in production.

### Rate limits

- `/api/employees*`: **60 requests a minute per signed-in user** (by user id), reads and writes together. Request 61 gets `429` with `Retry-After`; the count starts again a minute later. The limit is `EmployeeServiceProvider::REQUESTS_PER_MINUTE`.
- `POST /api/auth/login`: **5 attempts a minute per email + IP**, against password guessing. The limit is `AuthServiceProvider::LOGIN_ATTEMPTS_PER_MINUTE`.

Errors never leak a stack trace or internal class names.

## 5. Flutter app

The look of a production HR tool: Material 3, calm surfaces, one accent colour, the green kept for the highlight. Light and dark mode, following the device by default and switchable in the app.

### Flow

```text
Splash ──(no saved token)──────────────────────────▶ Login ──(signed in)──▶ Home
   │──(saved token, GET /auth/me 200)──────────────────────────────────────▶ Home
   │──(401 / 403: token deleted)───▶ Login, "Your session has expired. Please sign in again."
   └──(server unreachable / error)─▶ stays on Splash with the cause and Retry (a network blip never signs anyone out)
Home ──(Sign out, or any 401)──▶ Login
```

The screen follows the sign-in state (`AuthCubit`); there is no router. Splash, Login and Home cross-fade into each other.

### Splash

The brand mark scales and fades in with the app name, then a slim progress bar while the saved token is checked. No artificial delay.

### Login

- **Fields:** Email (email keyboard, autofill) and Password (show/hide toggle, autofill). Enter on the password submits.
- **Client checks** before calling the API: email required and well formed, password required.
- **Server answers:** `422` → the message under the email field; `403` → a banner "Only admins can use this app."; `429` and network errors → a banner with the message from the error table (section 5, States).
- **Sign in** button shows a spinner and the form is locked while signing in.
- **Wide (≥ 840 px):** split screen: a brand panel on the left (gradient, "Manage your team", three short benefits), the form in a card on the right. **Narrow:** the brand mark and title above the form.

### Session

- The token is kept in the platform's **secure storage** (Keychain on iOS and macOS, Keystore-encrypted storage on Android, browser storage on web) and sent as `Authorization: Bearer` on every request.
- Any `401` after sign-in signs out with "Your session has expired. Please sign in again." on the Login screen.
- **Sign out** (account menu): calls `POST /auth/logout` (best effort), deletes the token, shows Login.

### Home: one shell, three sizes

| Width | Layout |
| --- | --- |
| **≥ 1200 px** | **Dashboard style:** a sidebar on the left (brand, **Dashboard**, **Employees**; at the bottom the Theme menu and the admin's card with **Sign out**), each page with its own header (title, actions) and scrolling content |
| **600–1199 px** | A navigation rail (icons + labels) with the same destinations; Theme and account at the rail's foot |
| **< 600 px** | **Mobile style:** app bar (page title, Theme, account menu with Sign out), **bottom navigation bar** (Dashboard, Employees), a floating **Add** button on Employees |

Switching destinations cross-fades the page. Both pages share one summary (one request) and Employees keeps its loaded pages when you switch away and back; both refresh with pull to refresh or the Refresh button.

### Dashboard page

Everything comes from `GET /api/employees/summary`.

- A greeting ("Good morning, Admin") and today's date.
- **Stat cards:** Total, Active ("% of team"), Long service ("% of active"), Inactive. Counts count up.
- **Departments:** one bar per department with its head count; the green part of each bar is its long-service employees.
- **Long service:** the highlighted employees with the longest service first (avatar, name, years) and **View all**, which opens Employees filtered to Long service.
- **Recent joiners:** the five latest joining dates.
- Wide: a two-column grid of cards; narrow: stacked.

### Employees page

Everything v1 had, now with management:

- **Header:** title, Sort menu (Name A–Z · Longest service · Newest first), Refresh, and **Add employee** (a button on wide screens, the floating button on phones).
- **Overview, pinned toolbar** (search by name, email, designation, department or code; filter chips with counts from the summary: All · Long service · Active · Inactive), **results line** ("Showing 20 of 134") with the legend.
- **Server-side, paged:** changing search (after a 350 ms pause in typing), a chip or the sort asks the API for page 1 again; the toolbar stays and only the list shows the skeleton. An older answer that arrives late is ignored.
- **Infinite scroll:** 20 at a time; the next page loads as the end of the list comes into view, with a small spinner row. If it fails, the row says why with **Retry** and the loaded employees stay. After the last page: "That's everyone." No duplicates if the data changed in between.
- **The list:** a table when the content area is ≥ 1024 px (Employee · Role · Joined · Service · Status · actions), compact rows below it (two columns from 768 px). Table rows have a **⋮ menu** (Edit, Delete).
- **Highlighted employee:** green tint, a green accent bar on the leading edge **and** a "5+ yrs" badge with an icon, so the meaning isn't carried by colour alone.
- **Details:** tapping an employee opens a bottom sheet on phones, a dialog on wide screens (as v1), with **Edit** and **Delete** buttons.

### Employee form (add and edit)

- A dialog (up to 560 px wide) from 600 px, a full-screen page on phones. Title "Add employee" or "Edit employee"; edit shows the employee code.
- **Fields:** Name, Email, Designation, Department (suggests the departments that already exist as you type), Joining date (date picker, shown as "10 Dec 2026"), Active (switch).
- **Validation:** the section 4 rules, checked in the app when a field is left and on Save; `422` errors from the server appear under the matching field.
- **Save** shows a spinner and locks the form. Closing with unsaved changes asks "Discard changes?".
- **On success:** the form closes, a snackbar says "Lina Haddad added" or "Changes saved", and the list updates in place with the employee the server returned (its highlight comes from the server, never computed in the app).

### Delete

A confirmation dialog: "Delete Asha Rao?" / "This removes their employee record and account. This can't be undone." with Cancel and a red **Delete**. On success the row disappears and a snackbar says "Asha Rao deleted"; on failure a snackbar gives the reason and the row stays.

### Theme menu

System (the default: follows the device's light or dark setting, live) · Light · Dark, with the current choice ticked. Its icon shows the choice (monitor, sun, moon). The whole app cross-fades to the new colours. The choice is saved on the device and used from the first frame of the next launch; a missing or unknown saved value means System.

### States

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

  Raw exception text is never shown. A failed **refresh**, save or delete keeps the screen as it was and shows the message in a snackbar (a save failure in the form itself).
- *After add, edit or delete:* an edited employee is replaced in place, a deleted one is removed (the total drops by one), an added one appears after the list reloads page 1; the summary reloads quietly in the background.
- *Refreshing:* reloads page 1 and the summary; the list stays on screen; the Refresh button (or the pull indicator) spins for at least 0.6 s, so even a fast answer is seen, then a snackbar says "Employee list updated." (or why it failed).
- *Empty:* "No employees yet" ("Add your first employee to get started.") with **Add employee**; or "No matches" naming the search ("Nothing matches "xyz" in Inactive.") with **Clear filters**.

### Responsive, motion, accessibility

- Works from a small phone to a wide desktop window, portrait and landscape; content capped at a readable width. Survives 200% text on every screen.
- Motion: splash entrance, cross-fades between Splash, Login and Home and between destinations, staggered row entrance, count-up numbers, dialogs that scale in, hover and press feedback, 150–350 ms. All of it off when the OS asks to reduce motion.
- Every action has a label for screen readers; tap targets at least 48 dp; forms work with the keyboard alone (Tab order, Enter to submit, Esc closes a dialog).

**Config:** API base URL from `--dart-define=API_BASE_URL=...`; without it, `http://127.0.0.1:8000/api`, or `http://10.0.2.2:8000/api` on Android (the emulator's address for the host computer).

**Stack and structure:** the zero_40_flutter feature structure, feature-first. `flutter_bloc` (Cubit), `get_it`, `dio`, `corextra` (models, state equality, form validators, breakpoints, motion), `lucide_icons_flutter`, `shared_preferences` (theme), `flutter_secure_storage` (token). Full folder tree and rules in [frontend/AGENTS.md](../frontend/AGENTS.md).

```text
lib/
├── core/model/        # EmployeeModel, UserModel (CorextraJsonModel)
├── feature/auth/      # AuthRepo, AuthCubit (auto-login, login, logout), Splash and Login pages
├── feature/home/      # the shell: sidebar / rail / bottom bar, account menu
├── feature/employee/  # EmployeeRepo (list, add, edit, delete), list + filter + form cubits, Dashboard and Employees pages, form, details
├── feature/theme/     # ThemeCubit (saved through AppStorage), ThemeMenu
└── shared/utils/      # AppInterceptor (token, session, error messages), AppStorage (token + theme on the device)
```

## 6. Backend structure

API-only Laravel with **self-contained modules**: everything a feature owns lives in `app/Modules/<Module>/`, including its migrations, factory, seeder and exceptions. Same layering as the epic_api backend (controllers → services → repositories, interfaces in `Contracts/`), without global helpers or code scattered across `app/`. The one piece shared by every module, the response envelope, is a single class in `app/Http/Responses/`. Full folder tree and rules in [backend/AGENTS.md](../backend/AGENTS.md).

**`Auth` module** (sign-in, users, roles):

| Folder | Classes |
| --- | --- |
| `Controllers/` | `AuthController` (`login`, `me`, `logout`) |
| `Requests/` | `LoginRequest` |
| `Services/` | `AuthService` behind `Services/Contracts/AuthServiceInterface`: checks credentials and role, issues and revokes tokens |
| `Repositories/` | `UserRepository` behind `Repositories/Contracts/UserRepositoryInterface` |
| `Models/`, `Enums/` | `User` (Eloquent, `HasApiTokens`), `UserRole` (`admin`, `employee`) |
| `Middleware/` | `EnsureUserIsAdmin` (alias `admin`): `403` for anyone else |
| `Resources/` | `UserResource`, `AuthTokenResource` |
| `Database/` | `users` and `personal_access_tokens` migrations, `UserFactory`, `AdminSeeder` |
| `Routes/`, `Providers/` | `api.php`, `AuthServiceProvider` (bindings, login rate limit, `admin` alias, routes, migrations) |

**`Employee` module** (the HR records and the rule):

| Folder | Classes |
| --- | --- |
| `Controllers/` | `EmployeeController` (`index`, `summary`, `show`, `store`, `update`, `destroy`): one line each |
| `Requests/` | `ListEmployeesRequest` (page, per_page, search, filter, sort), `StoreEmployeeRequest`, `UpdateEmployeeRequest` (the section 4 table; shared rules in one place) |
| `Services/` | `EmployeeService` (pages, summary, add / edit / delete; DTOs for today), `EmployeeTenurePolicy` (the section 2 rule and its cutoff date, which the repository filters on), both behind interfaces |
| `Repositories/` | `EmployeeRepository` (queries; writes employee + user in one transaction) behind its interface |
| `Models/`, `DTO/`, `Enums/` | `Employee` (Eloquent, `belongsTo` user), `EmployeeData` (validated input), `EmployeeListQuery` (validated list query), `EmployeeDTO` (model + years + highlight), `EmployeeSummaryDTO` (the list itself is Laravel's paginator of `EmployeeDTO`s); `EmployeeFilter`, `EmployeeSort` |
| `Resources/`, `Exceptions/` | `EmployeeResource` (section 4 keys), `EmployeeSummaryResource`, `EmployeeNotFoundException` |
| `Database/` | migrations (incl. moving v1 names and emails into `users`), `EmployeeFactory`, `EmployeeSeeder` |
| `Routes/`, `Providers/` | `api.php` (`auth:sanctum`, `admin`, `throttle:employees`), `EmployeeServiceProvider` |

**Dependency direction:** `Employee` depends on `Auth` (an employee *has* a user), never the reverse. `Employee` uses `Auth`'s `User` model only for the Eloquent relation and the shared transaction.

## 7. Tests (acceptance)

Four layers, fastest first. Each one catches what the one before it can't.

| Layer | What it proves | Where | Speed |
| --- | --- | --- | --- |
| **Unit: logic** | Rules and decisions, with no database, network or screen | `backend/tests/Unit`; Flutter models, cubits, utils in `frontend/test` | milliseconds |
| **Unit: API** | Each endpoint (backend) and each API call (Flutter): path, body, envelope, status codes | `backend/tests/Feature` (Laravel's HTTP kernel, in-memory SQLite); Flutter data sources against a fake HTTP server | under a second each |
| **Widget** | Screens with fake data: states, layout at three widths, 200% text | `frontend/test` | about a second each |
| **Automated (end-to-end)** | The real app, the real API and a fresh seeded database, driven the way a user does it | `frontend/integration_test` | about a minute |

One command runs them: `scripts/test.sh` (`unit`, `e2e`, or everything by default).

Backend (PHPUnit), unit tests (logic):

- [x] Every row of the section 2 table against `EmployeeTenurePolicy`, with fixed dates (incl. 29 Feb both ways).
- [x] `EmployeeService` with an in-memory repository: years of service and highlight are worked out for "today"; an unknown id throws the not-found exception (show, update and delete), and nothing is written.
- [x] `AuthService` with an in-memory user repository: unknown email, wrong password and a user with no password all fail with the **same** message; a non-admin with the right password is refused; a token is issued with the configured expiry.
- [x] `ApiResponse`: every error type maps to its status and message (`422` with `errors`, `401`, `404`, `429` keeps `Retry-After`, `500`); a `500` hides its details unless debug is on; Laravel's "No query results for model" never reaches the client.

Backend, API tests (HTTP):

- [x] Auth: login returns a token, `expires_at` and the user; unknown email and wrong password give the **same** `422`; an employee (even with a password) gets `403`; a user without a password can't sign in; attempt 6 in a minute gets `429`; `me` returns the user; `logout` revokes the token (then `me` is `401`); no token, a bad token and an expired token get the `401` envelope.
- [x] Access: every employee endpoint is `401` without a token and `403` with an employee's token.
- [x] List and show: `200` in the envelope, exact JSON keys of section 4 (time frozen); `404` envelope for an unknown id; unknown routes and wrong methods use the envelope.
- [x] Paging: `meta` and page sizes (default 20, `per_page`, past the last page empty); `search` across name, email, designation, department and code; each `filter` (long service by the section 2 rule, incl. inactive and exactly-5-year employees left out); each `sort` with name ties; a bad `page`, `per_page`, `filter` or `sort` gives its `422`.
- [x] Summary: the counts, departments (with long service) in order, the five longest-serving and five newest; an empty company gives zeros and empty lists.
- [x] API docs: `/docs/api.json` is served in local and lists every endpoint.
- [x] Create: `201`, generated `employee_code`, a user with role `employee` and no password, highlight computed; every validation rule in section 4 gives its `422` field error (incl. a duplicate email, also an admin's).
- [x] Update: both tables change; keeping your own email is allowed, taking another user's is not; unknown id `404`.
- [x] Delete: the employee and its user are gone; unknown id `404`.
- [x] Rate limit: request 61 in a minute from one user gets `429` with `Retry-After`; another user is unaffected; a minute later requests work again.
- [x] Migration: v1 employees get users with their names and emails, and `down()` puts them back.

Flutter, unit tests (logic and API):

- [x] API calls against a fake HTTP server: login sends the trimmed, lower-cased email and the password, and reads the token and user; `me` and `logout` hit their paths; employees list, add (`POST`), edit (`PUT employees/{id}`) and delete send the right method, path and body; a response that isn't the envelope is an error.
- [x] Token storage: save, read and delete in secure storage.
- [x] Employee form cubit: add when there is no id, edit with one; saving → saved with the server's copy; a failure keeps the error; a second save while saving is ignored; editing a field clears the error.
- [x] Display text: initials, role line, "Joined" / "Starts", "1 year" / "7 years", the screen-reader label.
- [x] Models: `EmployeeModel` and `UserModel` read the API shapes; loose types convert, missing values never crash or turn a card green.
- [x] Envelope and errors: `data` is read from a success body, any other shape is an error; every error cause in the States table gives its message; `422` field errors are read per field.
- [x] Auth: no saved token → Login; saved token + `me` `200` → Home; `me` `401` → token deleted, Login with the expired message; server unreachable → Splash with Retry, token kept; sign in saves the token and its header is sent; sign out deletes it; a `401` on any later request → Login.
- [x] Login form: empty and malformed email, empty password; server `422` under the email field; `403` banner; spinner while signing in.
- [x] Employee list cubit: first page, load more (appends, stops after the last page, ignores a second call while loading, a failure keeps the list and offers Retry), filter / search / sort ask for page 1 with the query, a late older answer is ignored, refresh, edit in place, delete drops the row and the total, add reloads.
- [x] Summary cubit and the API calls: query parameters sent, `meta` and summary read.
- [x] Employee form: client validation; `422` errors under the right fields; add and edit send the right body; discard-changes prompt.
- [x] Delete: confirmation, then the row is gone; a failure keeps the row and explains why.
- [x] Shell: bottom bar on a phone, rail on a tablet, sidebar on a desktop; switching destinations; Sign out.
- [x] Dashboard: stat counts, department bars and long-service list from a sample summary; View all opens Employees on Long service.
- [x] Widget: highlighted vs not; filters, search, sort send the query; scrolling to the end loads the next page, a failed page shows Retry, the last page shows "That's everyone."; details, empty, no matches; theme menu.
- [x] 200% text fits, without overflow, on Login, Dashboard, Employees, the form and the details at phone, tablet and desktop widths.

Automated (end-to-end): the Flutter app on macOS against `php artisan serve` with its own SQLite file, migrated and seeded fresh for every run, so nothing touches the development database:

- [x] Sign in: a wrong password shows the server's message under the email; the demo admin reaches the dashboard with the seeded counts.
- [x] Session: a restarted app signs straight in with the saved token; after Sign out a restart shows Login.
- [x] Employee lifecycle on a desktop window: add (today's date: not highlighted, a new `EMP-` code); a duplicate email shows the server's `422` under the field; edit the joining date to ten years ago → highlighted, by the server's answer; set inactive → not highlighted; delete → gone.
- [x] Phone window: bottom bar, the Employees list, search, the details sheet, the full-screen add form.

## 8. Out of scope

- Password reset, and managing admins in the app (admins are created by the seeder; more can be added with `php artisan tinker`).
- Employees signing in (an employee self-service app): the data model is ready for it (section 3).
- Audit log, photos, departments as their own table, deployment.

Listed in the README as "What I'd add next".

## 9. Optional bonus (only if the core is submitted with time to spare)

The job description stresses AI agents. A small, clearly separated bonus would be an **"Ask about the team"** endpoint: an LLM with one tool (`list_employees`) that answers questions like "who is eligible for the long-service award?". Keep it behind a flag so the core app runs with no API key.
