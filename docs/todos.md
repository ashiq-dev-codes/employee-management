# Employee Management — assignment checklist

**Deadline:** 48 hours from 9 Dec 2026, 3:47 PM → **Fri 11 Dec 2026, ~3:45 PM**. Aim to submit Thu night.
**Submit:** GitHub repo link, sent on WhatsApp ("Once completed do share the github link").

## How we work

The exercise *requires* building with an AI agent, so this is not a "write it all yourself" project. The bar is different: **you must be able to explain every line in the technical review.**

1. Check `docs/spec.md`. If the step changes behaviour, update the spec first.
2. Claude builds the step.
3. Claude explains it simply, with Flutter / Laravel comparisons.
4. You run it and see it work.
5. **Explain it back** (answers are interview prep).
6. You commit, with your own message.

Markers: 🤖 Claude writes, you read and question · ✍️ you do it (installs, accounts, decisions, submission).

```text
0 Setup → 1 Backend → 2 Backend tests → 3 Flutter app → 4 Flutter tests → 5 Docs → 6 Submit → (7 Bonus)
```

Rough time: 0–2 ≈ 3 h · 3–4 ≈ 3 h · 5–6 ≈ 1.5 h.

---

## Phase 0 — Setup (~30 min)

- [x] 🤖 Install PHP and Composer: `brew install php composer` (PHP 8.6.0, Composer 2.11.3)
- [ ] ✍️ Read `docs/spec.md` top to bottom; change anything you disagree with **now**
- [x] 🤖 Create the Laravel app in `backend/` (`composer create-project laravel/laravel backend`, Laravel 13.46)
- [x] 🤖 Create the Flutter app in `frontend/` (`flutter create --org com.ashiq --project-name employee_management frontend`)
- [x] 🤖 Agent rules: root, `backend/` and `frontend/` `AGENTS.md` (clean DDD + UI principles); `CLAUDE.md` files point to them
- [x] ✍️ Create the GitHub repo (**public**): `ashiq-dev-codes/employee-management`
- [x] 🤖 First commit (docs, agent rules, both fresh apps) and push over the `github-ashiqdev` SSH remote

**Done when:** `php artisan serve` shows the Laravel welcome page and `flutter run` shows the counter app.

**Explain it back:**

- Why SQLite as the default instead of MySQL, and what changes in `.env` to switch?
- What's a "spec-driven approach", and where is ours?
- Name the backend layers (epic_api modules) and the Flutter layers (clean DDD), and which way the dependencies point.

## Phase 1 — Backend (~2 h)

- [x] 🤖 Self-contained `app/Modules/Employee/` (epic_api layering, minus global helpers and scattered files); API-only app, unused skeleton removed
- [x] 🤖 Module `Database/`: migration (spec §3), factory, seeder covering every case of spec §2 (dates relative to today); `Employee` model
- [x] 🤖 `EmployeeRepository` + interface (queries only)
- [x] 🤖 `EmployeeTenurePolicy` + interface: `yearsOfService()` / `isHighlighted()` (spec §2)
- [x] 🤖 `EmployeeService` + interface → `EmployeeDTO`; `EmployeeNotFoundException` renders the 404
- [x] 🤖 `EmployeeResource`, `EmployeeController`, module `Routes/api.php`, `EmployeeServiceProvider`
- [x] 🤖 CORS allows the Flutter web origin (Laravel's default: `api/*`, any origin)
- [ ] ✍️ `php artisan migrate:fresh --seed`, then open `http://127.0.0.1:8000/api/employees` and check the highlighted ones by hand

**Done when:** the JSON matches spec §4 and the edge cases are right (exactly 5 years → `false`).

**Explain it back:**

- Why does the backend compute `is_highlighted` instead of Flutter?
- Walk through `isHighlighted()` for someone who joined exactly 5 years ago today.
- What does an API Resource give you over `return Employee::all();`?
- Walk one request through the module: route → controller → service → repository → policy → DTO → resource.
- Why do controllers and services depend on interfaces, and where are they bound?
- What did you keep from the epic_api module pattern, and what did you change and why?
- Why are seed dates relative to `now()` instead of fixed dates?
- Rohan has `years_of_service: 5` but is green. Why is that correct, and why doesn't `isHighlighted()` use `yearsOfService() > 5`?

## Phase 2 — Backend tests (~45 min)

- [x] 🤖 Unit tests: every row of spec §2 against `EmployeeTenurePolicy`, with fixed dates (17 cases incl. 29 Feb both ways)
- [x] 🤖 Feature tests: list (200, sorted, exact keys, highlight per case, empty list), show (exact JSON, 404s), time frozen with `travelTo()`
- [x] 🤖 Proved the tests guard the rule: changing `<` to `<=` fails 4 tests, dropping `is_active` fails 2
- [ ] ✍️ `php artisan test` is green on your machine (23 tests, 76 assertions)

**Explain it back:**

- Why freeze time in these tests? What breaks if you don't?
- Which test would catch someone changing `<` to `<=`?

## Phase 3 — Flutter app (~2 h)

- [ ] 🤖 Packages: `flutter_bloc`, `get_it`, `dio`, `corextra`, `lucide_icons_flutter`, `device_preview` (+ `bloc_test` dev)
- [ ] 🤖 App shell: `main.dart`, `injection_container.dart`, `root.dart`, `app.dart`, `core/config`, `core/network`
- [ ] 🤖 Shared look: `AppColors` (incl. long-service green), `AppTheme` light/dark, `AppText`, spacing/duration constants
- [ ] 🤖 Domain: `Employee` entity, `EmployeeRepository` interface
- [ ] 🤖 Data: `EmployeeModel` DTO (`fromJson` → entity), `EmployeeRepositoryImpl` (Dio → `ApiException`)
- [ ] 🤖 `EmployeesCubit`: load, refresh, filter, search; sealed states
- [ ] 🤖 UI: summary header, legend, filter chips + search, `EmployeeCard` with badge, skeleton, empty / error views
- [ ] 🤖 Responsive grid (1 / 2 / 3 columns, max width) and motion (staggered entrance, animated state changes, reduce-motion)
- [ ] 🤖 Platform network access for local `http://` (macOS entitlement, iOS local networking, Android debug cleartext)
- [ ] ✍️ Run against the local API on iOS simulator / macOS / Chrome; stop the server and check the error + Retry state

**Done when:** the list matches the API, highlighted rows are green with a badge, the error state works, and it looks right on a phone, a tablet and a wide window in light and dark mode.

**Explain it back:**

- Why does the Android emulator need `10.0.2.2` instead of `127.0.0.1`?
- Why a badge as well as the green colour?
- Trace one tap on Retry from the button to the new list on screen.
- Why is `EmployeeRepository` an interface in `domain/` while its implementation lives in `data/`?
- Why are there no use-case classes in the Flutter app?

## Phase 4 — Flutter tests (~45 min)

- [ ] 🤖 `EmployeeModel.fromJson` → entity test
- [ ] 🤖 Cubit tests with a fake repository (loading → loaded, loading → failure, filter, search)
- [ ] 🤖 Widget tests: highlighted vs not highlighted card; Retry reloads
- [ ] ✍️ `flutter analyze` clean, `flutter test` green

## Phase 5 — Docs (~45 min)

- [ ] 🤖 Root `README.md`: what it is, screenshot, prerequisites, run backend, run frontend, run tests, switch to MySQL
- [ ] 🤖 README "How I used AI" section: spec first, then agent builds each step from it, how you checked the output (tests, manual edge cases, reading every diff), what you corrected
- [ ] 🤖 README "Decisions & trade-offs" and "What I'd add next" (auth, CRUD, pagination, search, deploy)
- [ ] ✍️ Take the screenshot(s) and put them in `docs/screenshots/`
- [ ] ✍️ Follow the README **from a fresh clone** in a temp folder: does it work exactly as written?

## Phase 6 — Submit

- [ ] ✍️ Final read of the spec: does the app still match it?
- [ ] ✍️ `git log` tells a clean story; push
- [ ] ✍️ Send the GitHub link on WhatsApp with one or two lines: stack, how to run, that AI agents were used spec-first
- [ ] ✍️ Prepare for the technical review: re-answer every "Explain it back" question out loud

## Phase 7 — Bonus (only if submitted early)

- [ ] 🤖 "Ask about the team" agent endpoint (spec §9): LLM + one `list_employees` tool, off unless an API key is set
- [ ] 🤖 Simple chat box in Flutter
- [ ] ✍️ Update the spec, README and push; send a short follow-up message
