# Employee Management

A small but complete employee system: a **Laravel API** and a **Flutter app**. An **admin signs in**, sees a **dashboard** of the team, and **adds, edits and deletes** employees. Employees who are **active** with **more than 5 years** of service are highlighted in green.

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

## Contents

1. [What it does](#what-it-does)
2. [Run it](#run-it)
3. [Run it from VS Code](#run-it-from-vs-code)
4. [How it works](#how-it-works)
5. [Tests](#tests)
6. [Documentation](#documentation)
7. [How I used AI](#how-i-used-ai)
8. [Decisions and trade-offs](#decisions-and-trade-offs)
9. [Before production](#before-production)
10. [What I'd add next](#what-id-add-next)

## What it does

- **Sign in, admins only.** A splash screen checks the saved sign-in with the API and goes straight in; otherwise the login page.
- **Dashboard:** stat cards (total, active, long service, inactive), department bars, the longest-serving people and recent joiners.
- **Employees:** search, filters, sort and refresh. A table on wide screens, rows on phones. Tap anyone for their details.
- **Add, edit, delete:** a form checked as you type and again by the server, "Discard changes?" before losing edits, and a confirmation before deleting.
- **Every size:** a bottom bar on phones, an icon rail on tablets, a sidebar on desktops. Light and dark mode. Clear loading, empty and error states with **Retry**.
- **The rule:** highlighted when **active** and the joining date is **before** today minus 5 years (exactly 5 years is not; 5 years and 1 day is; 29 February is handled). It lives in **one place**, the backend's `EmployeeTenurePolicy`. The app shows the API's `is_highlighted` and never works it out itself. Every case: [spec §2](docs/spec.md#2-business-rule-the-core-of-the-exercise).

**Demo admin:** `admin@example.com` / `password` (for local use only; see [Before production](#before-production)). Debug builds of the app open Login with it already filled in.

## Run it

**You need:**

| For | Install |
| --- | --- |
| The API | PHP 8.3+ and Composer 2 (macOS: `brew install php composer`). No database server: SQLite is built into PHP |
| The app | Flutter stable 3.50+, plus Chrome, Xcode (macOS / iOS) or Android Studio for your device |

**1. The API** (terminal 1):

```bash
cd backend
composer setup     # first time only: packages, .env, key, database, demo data
composer dev       # http://127.0.0.1:8000
```

**2. The app** (terminal 2):

```bash
cd frontend
flutter pub get
flutter run -d chrome     # or -d macos, an iOS simulator, an Android emulator
```

**3. Sign in** with the demo admin.

A real Android phone or iPhone needs one more step: see [frontend/docs/running.md](frontend/docs/running.md#each-device).

## Run it from VS Code

The project ships its VS Code setup (`.vscode/launch.json` and `.vscode/tasks.json`), so there is nothing to configure:

1. Open the **`employee-management` folder** in VS Code, with the **Flutter** extension installed.
2. Open **Run and Debug** (⇧⌘D / Ctrl+Shift+D).
3. The first time, run **backend (first-time setup)**.
4. Then pick **full stack (backend + frontend)** and press ▶. The app opens on the device in the status bar.

| Configuration | What it does |
| --- | --- |
| **full stack (backend + frontend)** | The API and the app together. Stopping one stops both |
| **backend (first-time setup)** | Once after cloning: packages, `.env`, database, demo data |
| backend | The API only, on port 8000 (reachable from phones on the same Wi-Fi) |
| backend (reset demo data) | Fresh demo data with dates relative to today |
| backend (database shell) | A SQL prompt on the database ([how to use it](backend/docs/database.md#query-it-from-the-terminal)) |
| frontend | The app only, in debug mode |
| frontend (profile mode) · frontend (release mode) | The app at release speed |
| frontend (network inspector) | The app with a floating panel listing every API request and response |
| backend tests · frontend tests | One app's tests |
| automated tests (full app) | The real app on macOS clicking through every journey, against a throwaway API |
| all tests | Every test of both apps |

Every **frontend** configuration first runs the **adb reverse API port** task: if an Android phone or emulator is plugged in, its `127.0.0.1:8000` now reaches your computer over USB; otherwise it does nothing. So the same configuration works on Chrome, macOS, the iOS simulator, the Android emulator and a real Android phone.

## How it works

```text
┌──────────────────────────┐   HTTP / JSON + token    ┌──────────────────────────┐        ┌─────────────────────────┐
│ Flutter app (frontend/)  │ ───────────────────────▶ │ Laravel API (backend/)   │ ─────▶ │ SQLite file             │
│ phones, tablets, desktop │ ◀─────────────────────── │ checks token + admin,    │ ◀───── │ database/database.sqlite│
│ shows what the API says  │   {status, message,data} │ validates, applies rule  │        │ users, employees, tokens│
└──────────────────────────┘                          └──────────────────────────┘        └─────────────────────────┘
```

1. **Sign in:** the app sends the email and password to `POST /api/auth/login`. The API checks them and the role (admins only) and returns a **token** that lasts 7 days.
2. **The token** is saved in the device's secure storage (Keychain / Keystore) and sent with every request. On the next launch the app checks it with `GET /api/auth/me` and goes straight in.
3. **Every request** passes the API's checks in order (valid token → admin → not too many requests → valid input) before any data is touched. A failed check returns an error in the same JSON shape as a success.
4. **Employees** come back with `years_of_service` and `is_highlighted` worked out for **today** by the API. The app only displays them.
5. **Saving** writes the employee and their user account together, in one transaction. The app then shows the employee the server sent back, so the highlight is always the server's.

| Part | Built as | Read more |
| --- | --- | --- |
| **API** | Self-contained modules (`Auth`, `Employee`): Route → checks → Form Request → Controller → Service → Repository → Model | [backend/README.md](backend/README.md) |
| **App** | By feature (`auth`, `home`, `employee`, `theme`): Page → Cubit → Repo → DataSource → Dio | [frontend/README.md](frontend/README.md) |
| **Database** | Two main tables, `users` (who can sign in) and `employees` (the HR record) | [backend/docs/database.md](backend/docs/database.md) |

```text
employee-management/
├── backend/     Laravel API          → backend/README.md, backend/docs/
├── frontend/    Flutter app          → frontend/README.md, frontend/docs/
├── docs/        spec.md (the contract), todos.md (the plan), screenshots/
├── scripts/     test.sh (every test layer)
└── .vscode/     Run and Debug configurations
```

## Tests

```bash
scripts/test.sh             # everything (about 45 seconds)
scripts/test.sh unit        # unit and API tests of both apps (about 10 seconds)
scripts/test.sh e2e         # the whole app on macOS against a real API
scripts/test.sh e2e chrome  # …or on another device from `flutter devices`
```

| Layer | Proves | Backend | App |
| --- | --- | --- | --- |
| **Unit: logic** | The rules, with no database, network or screen | `tests/Unit`: the rule table, services, error mapping | `test/`: models, cubits, checks, messages |
| **Unit: API** | Each endpoint and each API call | `tests/Feature`: every endpoint, role, validation message and error | `test/`: each call against a fake server |
| **Widget** | Every screen and state, at three widths and 200% text | | `test/` |
| **Automated** | The real app and API together, the way a user clicks | | `integration_test/`: sign in, restart, add → edit → delete, phone layout |

**145** backend tests, **165** app tests, **4** automated journeys. The automated run uses its own throwaway database (`backend/database/e2e.sqlite`, port 8001), so it never touches your data. Details: [spec §7](docs/spec.md#7-tests-acceptance).

## Documentation

| Doc | Read it for |
| --- | --- |
| [backend/README.md](backend/README.md) | Running the API, how a request flows, where things are, troubleshooting |
| [backend/docs/api.md](backend/docs/api.md) | Every endpoint with requests, responses and errors; Swagger at **http://127.0.0.1:8000/docs/api** and the per-request query log |
| [backend/docs/database.md](backend/docs/database.md) | How the SQLite file works, the tables, and **how to open and query it** (TablePlus, DB Browser, `php artisan db`) |
| [frontend/README.md](frontend/README.md) | Running the app, its screens, where things are |
| [frontend/docs/running.md](frontend/docs/running.md) | Every device (Chrome, macOS, iOS, Android, real phones), every VS Code configuration, troubleshooting |
| [frontend/docs/how-it-works.md](frontend/docs/how-it-works.md) | Start-up, sign-in, saving, errors and sign-out, step by step |
| [docs/spec.md](docs/spec.md) | The contract: the rule, data model, API, screens and tests |
| [docs/todos.md](docs/todos.md) | How the work was split into steps |
| [AGENTS.md](AGENTS.md) | Rules for anyone (or any AI agent) changing the code; one more per app |

## How I used AI

The assignment asked for an AI agent and a spec-driven process. This is how it went.

1. **Spec first.** Before any code, the agent and I wrote [docs/spec.md](docs/spec.md): the rule with every edge case as a table, the data model, the exact JSON, the screens and states, and the acceptance tests. [docs/todos.md](docs/todos.md) split the work into phases, each with "Explain it back" questions I answer myself.
2. **Rules for the agent.** [AGENTS.md](AGENTS.md) (with one per app) fixes the architecture, priorities (correct and safe first, then simple, structured, user-friendly, responsive, animated), dependency policy and code style, so every step follows the same conventions.
3. **Small steps, read and run.** The agent (Claude Code) built one phase at a time from the spec. I read each diff, ran it, and committed it myself.
4. **Checked, not trusted.**
   - Tests written from the spec's tables, in four layers: 145 backend tests, 165 Flutter tests and 4 automated journeys through the real app and API.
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
- `device_preview` 3.0.0 from pub.dev doesn't compile for web on this Flutter version; the app uses the same pinned fork as my production app, which does, and it runs in debug builds only.
- `pull_to_refresh`'s Material header crashed on a real Android tablet (it looks for Flutter's `MaterialLocalizations`, which the `material_ui` package doesn't provide); the list uses the package's plain custom header and footer instead.
- On a real Android tablet the app timed out: `10.0.2.2` only exists inside the emulator. The fix is `adb reverse` plus `127.0.0.1`, now built into the VS Code configurations.
- In v2, tests and runs in Chrome caught five bugs before they shipped: **the table's ⋮ menu opened the details instead** (the row's full-size tap layer sat on top of it; the widget test had passed by accident, because the details also have Edit and Delete); **Sign out did nothing** (a menu item with a `null` value counts as "menu closed"); the **department bars were empty** (a bare coloured box inside a `Stack` is 0 px tall); the login **brand panel overflowed at 200% text** on a short window; and a failed refresh's **"Unauthenticated." snackbar followed the user onto the login screen**.

## Decisions and trade-offs

- **The highlight is computed per request, not stored.** It changes every day by itself; a stored flag would need a scheduled job and could be stale.
- **"More than 5 years" compares dates, not whole years.** Someone at 5 years and 6 months shows `years_of_service: 5` but is highlighted, because they do have more than 5 years.
- **SQLite by default** so the project runs with one command and no database server; MySQL is a `.env` change.
- **One `status` / `message` / `data` envelope** for every response, so clients read a single shape and can show the server's `message` directly. It is built in one place for success and one for errors (Laravel's own 404 / 405 / 500 included), not by helpers sprinkled through controllers.
- **Pagination, search, filter and sort run on the server.** The app loads 20 at a time and asks for the next page as you scroll (pull up), so a company of 10,000 is as fast as one of 20; search and filters always cover everyone, not only the loaded pages. The Dashboard and chip counts come from one `GET /api/employees/summary`.
- **Swagger from the code.** Scramble builds the API docs (`/docs/api`, local only) from the routes, validation rules and Resources, so they can't go out of date.
- **A query log per request in development** (Laravel Debugbar) to catch N+1 queries early: the list runs a fixed number of queries whatever the page size.
- **The details view reuses the loaded list** instead of calling `GET /api/employees/{id}`: the data is already on screen, so there is no extra request or loading state.
- **Two tables, `users` and `employees`.** A user is *who can sign in* (name, email, password, role); an employee is *the HR record* (code, designation, department, joining date, active). Every employee has a user (with no password, so they can't sign in yet), and an admin is a user with no employee record. Keeping them apart means login code never touches HR data, an admin needn't be fake-employed, and giving employees a self-service login later is a password away, with no migration. They are written together in one transaction, and deleting a user cascades to the employee.
- **Bearer tokens (Sanctum), not cookies.** One mechanism for the phone, desktop and web builds. Tokens are stored hashed on the server, expire after 7 days and are revoked on sign-out. The app keeps its token in the platform's secure storage (Keychain, Android Keystore).
- **Admins only, checked on the server.** The `admin` middleware runs on every route; the app hiding screens is a convenience, not the protection. Unknown email and wrong password get the same `422`, and both run one password check, so response time doesn't reveal which emails exist.
- **Rate limits:** 60 requests a minute per signed-in user on employees (far above what the app uses), and 5 login attempts a minute per email + IP. Request 61 gets a `429` in the usual envelope with `Retry-After`.
- **The list updates in place after edit and delete** (and reloads page 1 after an add, since the sort decides where the new row lands) from the server's answer; the server's employee (with its computed highlight) is what's shown.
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
- CI on GitHub Actions running `scripts/test.sh` on every push.
- English/Arabic with right-to-left layout.
- Deployment: Docker for the API and a web build of the app.
