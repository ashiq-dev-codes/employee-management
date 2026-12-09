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

- **The backend owns the rule.** The API returns `is_highlighted` and `years_of_service`, so the rule lives in one place and is unit-tested once. Flutter only renders it.
- **"Today" is the server's date** (app timezone, `config/app.php`). Tests freeze it with `Carbon::setTestNow()`.
- **Leap years:** Carbon's `subYears(5)` handles 29 Feb (joining 29 Feb 2020 → 5 years complete after 1 Mar 2025).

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

Same shape for one employee. `404` with `{"message": "..."}` if not found.

Errors: Laravel's default JSON error format; `500` never leaks a stack trace when `APP_DEBUG=false`.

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

**Config:** API base URL from `--dart-define=API_BASE_URL=...`; default `http://127.0.0.1:8000/api` (Android emulator: `http://10.0.2.2:8000/api`).

**Stack and structure:** clean DDD, feature-first. `flutter_bloc` (Cubit), `get_it`, `dio`, `corextra`, `lucide_icons_flutter`. Full folder tree and rules in [frontend/AGENTS.md](../frontend/AGENTS.md).

```text
lib/features/employees/
├── domain/        # Employee entity, EmployeeRepository interface (pure Dart)
├── data/          # EmployeeModel DTO (fromJson → entity), EmployeeRepositoryImpl (Dio)
└── presentation/  # EmployeesCubit (load, refresh, filter, search), page, widgets
```

## 6. Backend structure

Clean DDD, feature-first under `app/Features/Employees/`. Full folder tree and rules in [backend/AGENTS.md](../backend/AGENTS.md).

| Layer | Classes |
| --- | --- |
| Domain | `Employee` entity (immutable, holds the section 2 rule), `EmployeeRepository` interface, `EmployeeNotFound` |
| Application | `ListEmployees`, `GetEmployee` use cases (get the repository and a PSR-20 clock injected) |
| Infrastructure | `EmployeeModel` (Eloquent), `EloquentEmployeeRepository` (model → entity), `EmployeesServiceProvider` |
| Http | `EmployeeController` (`index`, `show`), `EmployeeResource` (the section 4 JSON) |

Plus `database/migrations`, `database/factories/EmployeeModelFactory.php`, `database/seeders/EmployeeSeeder.php` and `routes/api.php`. `EmployeeNotFound` is turned into the `404` JSON in `bootstrap/app.php`.

## 7. Tests (acceptance)

Backend (PHPUnit):

- [ ] Unit: every row of the section 2 table against the pure `Employee` entity, with a fixed "today".
- [ ] Feature: `GET /api/employees` returns 200, all employees, sorted by name, with the exact JSON keys of section 4 (time frozen).
- [ ] Feature: `GET /api/employees/{id}` returns 404 JSON for an unknown id.

Flutter:

- [ ] `EmployeeModel.fromJson` parses the API shape and maps to the entity.
- [ ] Cubit (fake repository): loading → loaded, loading → failure, filter and search.
- [ ] Widget: a highlighted card shows the badge and green styling; a non-highlighted one doesn't; Retry reloads.

## 8. Out of scope

Auth, create/edit/delete, server-side pagination and search, deployment. Listed in the README as "what I'd add next".

## 9. Optional bonus (only if the core is submitted with time to spare)

The job description stresses AI agents. A small, clearly separated bonus would be an **"Ask about the team"** endpoint: an LLM with one tool (`list_employees`) that answers questions like "who is eligible for the long-service award?". Keep it behind a flag so the core app runs with no API key.
