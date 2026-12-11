# Agent Instructions

Source of truth for any coding agent (Claude Code, Cursor, Codex) in this repo. Read it before touching code, then the service file for the part you're changing: [backend/AGENTS.md](backend/AGENTS.md) or [frontend/AGENTS.md](frontend/AGENTS.md).

## What this is

A take-home assignment, grown into a small complete employee system: a Laravel API + Flutter app where an **admin signs in** and **views, adds, edits and deletes** employees, and the ones who are **active** with **more than 5 years** of service are highlighted in green. It must be built with an AI agent, **spec-first**, and I must be able to explain every line in the technical review.

## How we work

- **The spec is the contract.** [docs/spec.md](docs/spec.md) defines the rule, data model, API shape, UI and tests. Read it first. If a change alters behaviour, update the spec in the same step, before the code.
- **Track progress in [docs/todos.md](docs/todos.md).** Start at the first unchecked step and tick boxes as steps finish. Don't rely on chat history; it may be gone.
- **Explain what you write** in plain language, with Flutter / Laravel comparisons. Keep steps small enough that I can read the whole diff.
- **Git:** commit or push only when I ask in that message. Otherwise stop after the change and list the files you touched.
- **The highlight rule lives in one place:** the backend's `EmployeeTenurePolicy::isHighlighted()`. The API returns `is_highlighted`; Flutter renders it and never recomputes it.

## Principles

Every change should be, in this order of priority:

1. **Correct and safe.** Matches the spec, validates input at the edges, no secrets in code, no stack traces in API errors, no crashes on bad data.
2. **Simple and clean.** The smallest design that does the job well. Small files, obvious names, no clever code.
3. **Structured.** Clear layers with one job each (below). Anyone can guess where a piece of code lives.
4. **User-friendly.** Every screen has clear loading, empty, error and success states. Errors say what happened and offer a way out (Retry).
5. **Responsive.** Looks right from a small phone to a wide desktop window, in light and dark mode, at large text sizes.
6. **Attractive and animated.** Modern Material 3, consistent spacing and colour, smooth purposeful motion (entrance, state changes, feedback). Motion never blocks the user and respects "reduce motion".
7. **Future-proof.** Stable, well-maintained dependencies, current framework idioms, typed code, and seams (interfaces, config) where change is likely. No speculative features.

When two of these pull in opposite directions, the higher one wins.

## Architecture: layered, feature-first

Both apps are organised **by feature** (backend modules `Auth` and `Employee`; Flutter features `auth`, `home`, `employee`, `theme`), and each feature is split into layers with one job each. The backend uses **self-contained modules** (the epic_api module pattern I used at MVP, minus its weak spots); the Flutter app uses the **zero_40_flutter feature structure** I use at MVP, with corextra models. Full folder trees live in [backend/AGENTS.md](backend/AGENTS.md) and [frontend/AGENTS.md](frontend/AGENTS.md).

| Job | Backend (Laravel modules) | Frontend (Flutter, zero_40 structure) |
| --- | --- | --- |
| **Presentation:** HTTP or UI only, kept thin | `Controllers/`, `Resources/`, `Routes/` | `presentation/page`, `presentation/widget` |
| **Business logic** | `Services/` (`AuthService`, `EmployeeService`, `EmployeeTenurePolicy`) | `presentation/cubit` (`AuthCubit`, `LoginCubit`, `EmployeeListCubit`, `EmployeeFormCubit`, …) |
| **Contracts:** what a layer offers, as interfaces | `Repositories/Contracts`, `Services/Contracts` | `domain/repo`, `domain/data_source` (abstract classes) |
| **Data access:** database or API | `Repositories/` | `data/repo_impl`, `data/data_source_impl` → `api` (Dio) |
| **Data shapes** | `Models/` (Eloquent), `DTO/`, `Database/` (migration, factory, seeder) | `core/model/` (`EmployeeModel` with corextra's `CorextraJsonModel`), `core/enum/` |
| **Wiring** | `Providers/<Module>ServiceProvider` | `injection_container.dart` + each feature's `<name>_injection.dart` |

Rules:

- **One direction:** presentation → logic → data access. Data access never imports presentation.
- **Depend on interfaces at layer boundaries.** Controllers get service interfaces, services get repository/policy interfaces, Cubits get the abstract repo. Bindings live in one place per app.
- **The 5-year rule is pure and testable:** `EmployeeTenurePolicy` takes "today" as an argument, so tests pass any date.
- **Only the files a feature needs.** No empty folders, no pass-through layers with nothing in them.
- **A feature owns everything it needs.** Backend: all of it inside `app/Modules/<Module>/`, no global helpers or app-level models. Flutter: inside `feature/<name>/`, with models in `core/model/` (shared by features, as in zero_40); app setup lives in `core/` and truly reusable UI in `shared/`.

## Dependency policy

Default: use the framework. Add a package only when it does something hard to get right, is the declared stack, or is clearly worth its maintenance cost. Before adding a runtime dependency, say in the step's explanation what it does that we can't write in under 30 clear lines. Per-stack lists are in the service files.

## Configuration

One settings source per app: Laravel's `config/*.php` (read with `config()`, never `env()` outside `config/`) and Flutter's `lib/core/config/config.dart` (the only file that calls `String.fromEnvironment`). No secrets in either app; `.env` is gitignored and `.env.example` documents every key.

## Code style (universal)

- **Small, obvious functions.** One job each; a long function becomes a short summary that calls well-named private helpers.
- **No premature abstraction.** Interfaces only at the layer boundaries above; elsewhere, extract on the third caller, not a hypothetical one.
- **Validate at boundaries only:** HTTP input, the database, JSON from the API. Trust internal callers.
- **Same order in every file:** imports → constants → types → public API → private helpers.
- **Comments:** each class gets a one-line description of its job; inline comments explain *why*, never *what*. No section labels in short files, no stale TODOs, no unused helpers.
- **Types everywhere public.** PHP `declare(strict_types=1)`, typed properties and return types; Dart with no `dynamic` outside JSON parsing.

## Layout

```text
employee-management/
├── AGENTS.md      # this file (CLAUDE.md points here)
├── README.md      # how to run, decisions, how AI was used
├── docs/          # spec.md, todos.md, screenshots/
├── backend/       # Laravel API (backend/AGENTS.md)
└── frontend/      # Flutter app (frontend/AGENTS.md)
```

## Commands

```bash
# backend
cd backend && php artisan migrate:fresh --seed && php artisan serve
cd backend && php artisan test

# frontend
cd frontend && flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
cd frontend && flutter analyze && flutter test

# every test layer (spec §7): unit + API of both apps, then the full app against a real API
scripts/test.sh            # or: scripts/test.sh unit | scripts/test.sh e2e [device]
```
