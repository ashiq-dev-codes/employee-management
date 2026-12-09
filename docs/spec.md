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

Laravel's standard JSON shapes, no custom envelope:

- Success: `{"data": ...}`
- Error: `{"message": "..."}` with the matching HTTP status

### `GET /api/employees`

Returns all employees, sorted by `name` ascending.

```json
{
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

`{"data": {...}}` with one employee. Unknown id → `404 {"message": "Employee not found."}`; a non-numeric id or unknown route → `404`.

Errors never leak a stack trace when `APP_DEBUG=false`.

## 5. Flutter app

One screen: **Employees**. Material 3, light and dark mode.

**Content**

- **Summary header:** three counts: Total, Active, and "Long service" (highlighted). Counted from the API fields, not recomputed.
- **Legend:** green swatch + badge = "Active, more than 5 years".
- **Filter chips:** All · Long service · Active · Inactive. **Search** by name, designation or department. Both are client-side on the loaded list.
- **Employee card:** avatar with initials, name, designation · department, joining date, years of service, Active / Inactive chip.
- **Highlighted card:** green tint, green accent border **and** a "5+ yrs" badge with an icon, so the meaning isn't carried by colour alone.

**States:** skeleton cards while loading; error view with the message and **Retry**; empty view ("No employees yet", or "No matches" when a filter or search hides everything, with a "Clear filters" button); pull to refresh.

**Responsive:** one column on phones, two on tablets, three on wide screens; content capped at a readable max width and centred. Survives 200% text scale.

**Motion:** staggered fade-and-slide entrance for cards, animated transitions between states and when filters change, 150–350 ms. Turned off when the OS asks to reduce motion.

**Config:** API base URL from `--dart-define=API_BASE_URL=...`; without it, `http://127.0.0.1:8000/api`, or `http://10.0.2.2:8000/api` on Android (the emulator's address for the host computer).

**Stack and structure:** the zero_40_flutter feature structure, feature-first. `flutter_bloc` (Cubit), `get_it`, `dio`, `corextra` (models, state equality, breakpoints, motion), `lucide_icons_flutter`. Full folder tree and rules in [frontend/AGENTS.md](../frontend/AGENTS.md).

```text
lib/
├── core/model/employee/employee_model.dart   # EmployeeModel with CorextraJsonModel
└── feature/employee/
    ├── domain/        # EmployeeDataSource, EmployeeRepo (abstract classes)
    ├── data/          # EmployeeDataSourceImpl (Dio `api`), EmployeeRepoImpl
    └── presentation/  # EmployeeListCubit (load, refresh), EmployeeFilterCubit (chip, search), page, widget/
```

## 6. Backend structure

API-only Laravel with **self-contained modules**: everything the feature owns lives in `app/Modules/Employee/`, including its migration, factory, seeder and exception. Same layering as the epic_api backend (controllers → services → repositories, interfaces in `Contracts/`), without global helpers or code scattered across `app/`. Full folder tree and rules in [backend/AGENTS.md](../backend/AGENTS.md).

| Folder | Classes |
| --- | --- |
| `Controllers/` | `EmployeeController` (`index`, `show`): one line each, returns a Resource |
| `Services/` | `EmployeeService` (builds DTOs for today), `EmployeeTenurePolicy` (the section 2 rule), both behind interfaces in `Services/Contracts/` |
| `Repositories/` | `EmployeeRepository` (queries) behind `Repositories/Contracts/EmployeeRepositoryInterface` |
| `Models/`, `DTO/` | `Employee` (Eloquent), `EmployeeDTO` (model + years + highlight) |
| `Resources/`, `Exceptions/` | `EmployeeResource` (section 4 keys), `EmployeeNotFoundException` (renders the 404) |
| `Database/` | migration, `EmployeeFactory`, `EmployeeSeeder` |
| `Routes/`, `Providers/` | `api.php`, `EmployeeServiceProvider` (bindings + loads routes and migrations) |

## 7. Tests (acceptance)

Backend (PHPUnit):

- [x] Unit: every row of the section 2 table against `EmployeeTenurePolicy`, with fixed dates (incl. 29 Feb both ways).
- [x] Feature: `GET /api/employees` returns 200, all employees, sorted by name, exact JSON keys of section 4 (time frozen).
- [x] Feature: `GET /api/employees/{id}` returns `404 {"message"}` for an unknown id.

Flutter:

- [x] `EmployeeModel.fromJson` reads the API shape; loose types convert, missing values never crash or turn a card green.
- [x] Cubits (fake repo): loading → success, loading → failure, Retry, refresh keeps the list on failure; filter and search.
- [x] Widget: a highlighted card shows the badge and green border; a non-highlighted one doesn't; error → Retry → list; filter, no matches, clear filters, empty list.

## 8. Out of scope

Auth, create/edit/delete, server-side pagination and search, deployment. Listed in the README as "what I'd add next".

## 9. Optional bonus (only if the core is submitted with time to spare)

The job description stresses AI agents. A small, clearly separated bonus would be an **"Ask about the team"** endpoint: an LLM with one tool (`list_employees`) that answers questions like "who is eligible for the long-service award?". Keep it behind a flag so the core app runs with no API key.
