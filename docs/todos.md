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
- [x] 🤖 Agent rules: root, `backend/` and `frontend/` `AGENTS.md` (architecture + UI principles); `CLAUDE.md` files point to them
- [x] ✍️ Create the GitHub repo (**public**): `ashiq-dev-codes/employee-management`
- [x] 🤖 First commit (docs, agent rules, both fresh apps) and push over the `github-ashiqdev` SSH remote

**Done when:** `php artisan serve` shows the Laravel welcome page and `flutter run` shows the counter app.

**Explain it back:**

- Why SQLite as the default instead of MySQL, and what changes in `.env` to switch?
- What's a "spec-driven approach", and where is ours?
- Name the backend layers (epic_api modules) and the Flutter layers (zero_40 structure), and which way the dependencies point.

## Phase 1 — Backend (~2 h)

- [x] 🤖 Self-contained `app/Modules/Employee/` (epic_api layering, minus global helpers and scattered files); API-only app, unused skeleton removed
- [x] 🤖 Module `Database/`: migration (spec §3), factory, seeder covering every case of spec §2 (dates relative to today); `Employee` model
- [x] 🤖 `EmployeeRepository` + interface (queries only)
- [x] 🤖 `EmployeeTenurePolicy` + interface: `yearsOfService()` / `isHighlighted()` (spec §2)
- [x] 🤖 `EmployeeService` + interface → `EmployeeDTO`; `EmployeeNotFoundException` renders the 404
- [x] 🤖 `EmployeeResource`, `EmployeeController`, module `Routes/api.php`, `EmployeeServiceProvider`
- [x] 🤖 CORS allows the Flutter web origin (Laravel's default: `api/*`, any origin)
- [x] ✍️ `php artisan migrate:fresh --seed`, then open `http://127.0.0.1:8000/api/employees` and check the highlighted ones by hand *(10 Dec: all 20 match an independent calculation of the rule, incl. exactly 5 years, 5 years + 1 day, 29 Feb and a future date)*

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
- [x] ✍️ `php artisan test` is green on your machine (25 tests after Phase 5b)

**Explain it back:**

- Why freeze time in these tests? What breaks if you don't?
- Which test would catch someone changing `<` to `<=`?

## Phase 3 — Flutter app (~2 h)

- [x] 🤖 Packages: `flutter_bloc`, `get_it`, `dio`, `corextra`, `lucide_icons_flutter` (+ `bloc_test` dev). `device_preview` dropped: 3.0.0 doesn't compile for web
- [x] 🤖 zero_40_flutter structure: `core/config` (`AppConfig`, `api`), `core/model`, `core/enum`, `feature/employee/{domain,data,presentation}`, `shared/`
- [x] 🤖 Shared look: `AppColors`, `AppTheme` light/dark, `HighlightColors` (the green, per mode), `AppText`, constants
- [x] 🤖 `EmployeeModel` with corextra's `CorextraJsonModel`; `EmployeeDataSource` + `EmployeeRepo` (abstract) and their impls; `ErrorHandler`
- [x] 🤖 `EmployeeListCubit` (load, refresh that keeps the list) + `EmployeeFilterCubit` (chip, search); states with `CorextraDataClass`
- [x] 🤖 UI: header + legend, counts, search + filter chips with counts, `EmployeeCard` with badge, skeleton, empty / no-matches / error views
- [x] 🤖 Responsive grid (1 / 2 / 3 columns, max width, lazy rows) and motion (staggered entrance, count-up, animated state switch, reduce-motion)
- [x] 🤖 Platform network access for local `http://` (macOS entitlement, iOS local networking, Android debug cleartext)
- [x] 🤖 Checked in Chrome against the local API: desktop dark, phone light, tablet; filter, search, clear filters, server down → error → Retry
- [x] ✍️ Run it yourself on the iOS simulator / macOS; try 200% text size *(10 Dec: runs on both against the live API; 200% text is now a widget test at three widths)*

**Done when:** the list matches the API, highlighted rows are green with a badge, the error state works, and it looks right on a phone, a tablet and a wide window in light and dark mode.

**Explain it back:**

- Why does the Android emulator need `10.0.2.2` instead of `127.0.0.1`?
- Why a badge as well as the green colour?
- Trace one tap on Retry from the button to the new list on screen.
- Why are `EmployeeRepo` and `EmployeeDataSource` abstract in `domain/` while their implementations live in `data/`?
- What does `CorextraJsonModel` do for `EmployeeModel`, and what happens if the API sends `"is_active": "1"` or leaves a key out?
- Why two cubits (list and filter) instead of one?

## Phase 4 — Flutter tests (~45 min)

- [x] 🤖 `EmployeeModel` tests (API shape, loose types, missing values, constructor keys, equality) + `extractListData` and `ErrorHandler` tests
- [x] 🤖 Cubit tests with a fake repo: list (loading → success/failure, Retry, refresh keeps the list) and filter (chips, search, clear)
- [x] 🤖 Widget tests: highlighted vs normal card; page loading → list, error → Retry → list, filter, no matches → clear, empty
- [x] 🤖 Proved the tests guard the app: defaulting `is_highlighted` to true, dropping the list on a failed refresh, and recomputing the highlight in the card each fail their test
- [x] ✍️ `flutter analyze` clean, `flutter test` green on your machine (47 tests after Phase 5c)

**Explain it back:**

- Why does the test helper `FakeEmployeeRepo` implement `EmployeeRepo` instead of mocking Dio?
- Which test fails if someone makes the card green for every active employee?
- Why do the widget tests wrap the card in `AdaptiveRow`?

## Phase 5 — Docs (~45 min)

- [x] 🤖 Root `README.md`: what it is, screenshots, prerequisites, run backend, run frontend (incl. Android emulator and a real phone), run tests, switch to MySQL, API
- [x] 🤖 README "How I used AI" section: spec first, agent rules, small steps, how the output was checked (tests, deliberate breaks, manual runs), what you corrected
- [x] 🤖 README "Decisions and trade-offs" and "What I'd add next"
- [x] 🤖 Screenshots in `docs/screenshots/`: desktop light/dark, phone light/dark, server-down error
- [x] 🤖 Short `backend/README.md` and `frontend/README.md` instead of the framework defaults
- [x] 🤖 Followed the README from a clean copy of the repo's files: `composer setup` seeds 20 (8 highlighted), 23 + 34 tests pass
- [ ] ✍️ Read the "How I used AI" section and make it your own words: it is what you'll be asked about
- [ ] ✍️ After pushing, do a real `git clone` into a temp folder and run it once more

## Phase 5b — Review feedback: envelope, production UI, real-device run

- [x] 🤖 Spec first: §4 envelope `{"status", "message", "data"}` for every response; §5 production layout (app bar, pinned toolbar, table / tiles, sort, details sheet)
- [x] 🤖 Backend: `App\Http\Responses\ApiResponse` + one exception renderer in `bootstrap/app.php`; `EmployeeNotFoundException` is now a `NotFoundHttpException`; 500s hide details
- [x] 🤖 Backend tests: envelope on success, 404, unknown route, 405 (with `Allow`), hidden 500 → 25 tests
- [x] 🤖 Flutter: `extractListData` reads the envelope strictly; `EmployeeSort` + sort in the filter cubit ("Clear filters" keeps the sort)
- [x] 🤖 Flutter UI: app bar with sort and Refresh, compact stat cards on phones, pinned search + chips, results line + legend, table from 1024 px, tiles below, details bottom sheet / dialog with copy email
- [x] 🤖 Flutter tests: envelope, sort, tile and table row, details, Refresh → 44 tests; proved the row test catches "green for every active employee"
- [x] 🤖 VS Code: every frontend config runs `adb reverse` and uses `127.0.0.1`, so one config works on Chrome, macOS, iOS simulator, emulator and a real phone; plus a first-time setup config
- [x] 🤖 README, AGENTS files and screenshots (incl. details views) updated
- [x] ✍️ Run against the live API on Chrome (desktop + phone layout), macOS and the iOS simulator (list, details, dark mode, sort); Android APK builds. The tablet was busy with another app, so Chrome took its place
- [ ] ✍️ Run **backend (reset demo data)** before the demo, so the seeded edge cases match the day

**Explain it back**

- Where is the envelope built for a success, and where for an error? Why is there no try/catch in the controller?
- What does `ApiResponse::fromThrowable()` return for an unknown route, a wrong method, and a database crash with `APP_DEBUG=false`?
- Why does `extractListData` throw instead of returning an empty list when `data` is missing?
- Why did `10.0.2.2` time out on the tablet, and what does `adb reverse tcp:8000 tcp:8000` change?
- Why does the details sheet not call `GET /api/employees/{id}`?
- Why is the "compact" decision for stat cards made in `SummaryHeader` and not inside each card?

## Phase 5c — Final checks before submitting

- [x] 🤖 Every highlighted employee checked against an independent calculation of spec §2: 20 of 20 right
- [x] 🤖 Builds for all four targets: Chrome, macOS, iOS simulator, Android APK
- [x] 🤖 New widget test: 200% text at phone, tablet and desktop widths, list and details. It found a real bug: the app bar title overflowed by 65 px on a phone; fixed with `Flexible` (the test fails without it) → 47 tests
- [x] 🤖 App checked against the spec, section by section: one mismatch, the app bar was specced to collapse on scroll but is fixed; the spec now describes the fixed bar
- [x] ✍️ Commit the iOS/macOS CocoaPods files Flutter generated on the first native build (`Podfile.lock`, `project.pbxproj`, `contents.xcworkspacedata`)
- [x] 🤖 Rate limit: 60 requests a minute per IP on `/api/employees*` (spec §4), `429` in the envelope with `Retry-After`; new feature test, which fails without the limit → 26 backend tests
- [x] 🤖 README "Before production" checklist: debug off, login (Sanctum), CORS locked to the app's domain, HTTPS, trusted proxies + shared cache for the limit, real database, caching, monitoring
- [x] 🤖 Theme menu in the app bar: System (default) · Light · Dark, saved on the device with `shared_preferences`, read before the first frame, cross-fade between themes (spec §5) → new `feature/theme/`
- [x] 🤖 Loading shimmer (`SkeletonShimmer`), error screens per cause (offline, timeout, 429, server, bad data) with Retry, empty states with Refresh / a "No matches" line naming the search → 61 Flutter tests
- [x] 🤖 Checked in Chrome: theme switch and its saved choice after a reload, the shimmer, a real 429 screen
- [x] 🤖 Retake the README screenshots (done in Phase 5d)

**Explain it back**

- Why did "Employees" overflow at 200% text, and why does wrapping it in `Flexible` fix it without hiding the title from screen readers?
- How does the 200% test prove there's no overflow when it never checks for one by name?
- What happens on request 61 in a minute, and what does the `Retry-After` header tell the client?
- Why is the limit counted per IP, and why would it break behind a load balancer without trusted proxies?
- Why is `APP_DEBUG=true` fine on your laptop but dangerous on a server?
- Why is the saved theme read in `main()` before `runApp`, and what would the user see if it were read later?
- Why does `ThemeCubit` live above `MaterialApp` while the employee cubits live inside the page?
- How does `ShaderMask` with `BlendMode.srcATop` paint the shimmer only on the grey shapes?
- Which screen does a `429` show, and why not the server's "Too Many Attempts."?

## Phase 5d — A complete employee system (v2)

- [x] 🤖 Spec v2 first: two tables (`users` with `role`, `employees` with `user_id`), Sanctum tokens, admin-only API, login / me / logout, add / edit / delete with the validation table, splash, login, dashboard, adaptive shell, form and delete flows, acceptance tests (§3–§8)
- [x] 🤖 Backend (a second agent, working from the spec): `Auth` module (users, roles, login with one hash check, 7-day tokens, `admin` middleware, 5 logins a minute), Employee writes in one transaction with generated `EMP-0001` codes, Form Requests with the spec messages, a data migration moving v1 names and emails into `users` → 102 tests. Reviewed: tests and Pint re-run, sign-in, routes and repository read
- [x] 🤖 Flutter sign-in: token in secure storage + `AuthSession`, `AuthInterceptor` (Bearer header; a 401 ends the session), `AuthCubit` gate in `app.dart` (Splash · Login · Home), splash with Retry, login page (split screen on wide windows)
- [x] 🤖 Flutter home: bottom bar < 600 px, rail to 1199 px, sidebar from 1200 px with Theme and the account; dashboard (greeting, 4 stat cards, department bars, long service with View all, recent joiners)
- [x] 🤖 Flutter add / edit / delete: form as a dialog or full page, client + server (422) errors per field, department suggestions, date picker, "Discard changes?", row ⋮ menu, Edit / Delete in the details, delete confirmation, in-place list updates → 115 Flutter tests
- [x] 🤖 Bugs caught by tests and the Chrome runs, all fixed: the table's ⋮ opened the details (a tap layer on top of it; the test now clicks the icon, fails on missed taps, and fails without the fix), Sign out did nothing (`null` menu value), empty department bars (0-height fill), login brand panel overflow at 200% text, a stale "Unauthenticated." snackbar on the login screen, centred titles on Apple platforms
- [x] 🤖 Checked in Chrome against the real API at 375, 800 and 1400 px: wrong password (422), sign in, reload auto-login, add (incl. a duplicate email's 422), delete, revoked token → Login with the expired note, sign out
- [x] 🤖 README, AGENTS files and spec §7 updated
- [ ] ✍️ Run on macOS and the iOS simulator once, to see the token survive a restart in the Keychain (macOS: proven by the automated "session" journey; the iOS simulator is still to do)
- [x] 🤖 Retake the README screenshots (headless Chrome, real API): login (phone + wide), dashboard (desktop + phone, light + dark), Employees, the edit form, the delete confirmation, details, the add form on a phone, server unreachable

**Explain it back**

- Why two tables? (A user is *who can sign in*; an employee is *the HR record*. Login never touches HR data, an admin isn't a fake employee, and employee self-service later is a password away with no migration. One transaction writes both; deleting the user cascades.)
- What happens, step by step, from tapping **Sign in** to seeing the dashboard? Where is the token stored, and who adds it to each request?
- Why does a wrong email and a wrong password get the exact same answer, and why does the server still check a password hash for an unknown email?
- Why is admin-only checked by middleware on the server, when the app already shows only admin screens?
- The app is open, the token is revoked on the server, the admin taps Refresh. Trace what happens until Login shows "Your session has expired".
- Why does the splash keep the token on a network error but delete it on a `401`?
- Why does Edit from the details sheet close the sheet first and then run on the page's context?
- Why does the list update in place after a save instead of reloading, and where does the new employee's highlight come from?
- Why did the department bars draw nothing, and what does `heightFactor: 1` change?
- Why did Sign out do nothing when the menu item's value was `null`?
- Why did clicking ⋮ open the details, and why did the widget test still pass? What does `hitTestWarningShouldBeFatal` add?
- Where does the layout switch between bottom bar, rail and sidebar, and why by window width, not by device?

## Phase 5e — Test layers: unit (logic + API) and automated (full app)

- [x] 🤖 Spec §7 first: four layers (unit logic, unit API, widget, automated end-to-end), what each proves, one command
- [x] 🤖 Backend unit tests: `EmployeeService`, `AuthService` (in-memory repositories), `ApiResponse` error mapping → 126 backend tests
- [x] 🤖 Flutter unit tests: the two API data sources against a shared fake HTTP server, token storage, `EmployeeFormCubit`, display text → 142 Flutter tests
- [x] 🤖 Automated: `integration_test` journeys (sign in, session across restarts, employee lifecycle, phone window) against a real API on a throwaway database → 4 journeys, about 35 s on macOS. First runs caught three test bugs (a name also in the search box, `setSurfaceSize` not changing MediaQuery, the form dialog containing the date picker's field) and one script bug (a `kill` in the cleanup failing the run under `set -e`)
- [x] 🤖 `scripts/test.sh`: unit and API tests of both apps, then the automated run
- [x] 🤖 README, AGENTS files: how to run each layer

**Explain it back**

- What does each layer catch that the one before can't? Why not test everything end-to-end?
- Why do the backend unit tests use in-memory repositories instead of the database, and what do the API tests then add?
- How does a Flutter data-source test check the request without a server?
- Why does the automated run use its own SQLite file, and why `--no-reload` on `artisan serve`?
- How does the automated test prove the highlight comes from the server and not from Dart?

## Phase 5f — My code style: zero_40 (Flutter), epic_api (backend), corextra everywhere

- [x] 🤖 Compared both apps with zero_40_flutter and epic_api; decisions: token in secure storage behind an `AppStorage` class, theme in `AppStorage`, corextra helpers everywhere they fit, backend kept (it already has epic_api's module shape, including the policy interface)
- [x] 🤖 Flutter: one `AppInterceptor` (Bearer token, keeps the sign-in token, ends the session on 401/403 via `DioExtras`, every error message), `AppStorage` + `LocalStorage` keys, `AppConfig.token` loaded in `main()`
- [x] 🤖 Flutter auth in zero_40's shape: one `AuthDataSource`, a pass-through `AuthRepo`, `LogInParam`, one `AuthCubit` (autoLogin from the splash, login, logout); removed `AuthSession`, `AuthInterceptor`, `LoginCubit`, the local data source and the theme repo
- [x] 🤖 corextra: `FormValidators` (spec §4 wording as `message:`) replaced the app's `Validators`; `isStringEmpty`, `debugLog`, `DioErrorHandler` for no-answer errors
- [x] 🤖 Tests rewritten for the new pieces; `flutter analyze` clean, 141 Flutter tests green
- [x] 🤖 Removed `device_name` from the login (spec, API docs, backend, Flutter): nothing used it; every token is named `app`
- [x] 🤖 Refresh you can see: the spinner stays at least 0.6 s (`kMinBusy`), then "Employee list updated." or the error (spec §5 first)
- [ ] 🤖 Automated run (`scripts/test.sh e2e`) green after the change

**Explain it back**

- Walk one request through `AppInterceptor`: what happens on the way out, on a sign-in answer, on a 401?
- Why does a 401 for an *old* token not sign out a newer session?
- Why is `AuthCubit` a lazy singleton, and who starts the auto-login?

## Phase 5g — Server-side paging, summary, API docs

- [x] 🤖 Backend: `GET /api/employees` with `page`, `per_page`, `search`, `filter`, `sort` and `meta`; `GET /api/employees/summary`; users eager-loaded (`with('user')`, no N+1) → 145 backend tests
- [x] 🤖 Swagger at `/docs/api` (Scramble, local only); Laravel Debugbar (dev) saves each request's queries in `storage/debugbar`, browsed at `/_debugbar/open`
- [x] 🤖 Flutter: paged `EmployeeListCubit` (query, debounced search, late answers dropped) and `EmployeeSummaryCubit` (replaces the filter cubit); `SmartRefresher` (`pull_to_refresh`) for pull to refresh and infinite scroll, with our own `EmployeeListHeader` (the package's Material headers crash without `MaterialLocalizations`); `device_preview` from a pinned fork, debug only
- [x] 🤖 Tests rewritten (`FakeEmployeeRepo` answers pages and summaries and records requests); `flutter analyze` clean, 165 Flutter tests green
- [ ] 🤖 Automated run (`scripts/test.sh e2e`) green after the change (the robot now waits for search results; last run stalled with the app window in the background)

**Explain it back**

- Why does every page-1 request bump a counter, and what does that protect against?
- Why does an add reload page 1, but an edit only replaces the row?
- How would you spot an N+1 query here, and what prevents it?

## Phase 6 — Submit

- [ ] ✍️ Final read of the spec: does the app still match it?
- [ ] ✍️ `git log` tells a clean story; push
- [ ] ✍️ Send the GitHub link on WhatsApp with one or two lines: stack, how to run, that AI agents were used spec-first
- [ ] ✍️ Prepare for the technical review: re-answer every "Explain it back" question out loud

## Phase 7 — Bonus (only if submitted early)

- [ ] 🤖 "Ask about the team" agent endpoint (spec §9): LLM + one `list_employees` tool, off unless an API key is set
- [ ] 🤖 Simple chat box in Flutter
- [ ] ✍️ Update the spec, README and push; send a short follow-up message
