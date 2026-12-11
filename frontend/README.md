# Employee Management: the app (frontend)

The Flutter app. An **admin signs in**, sees a **dashboard** of the team, and **adds, edits and deletes** employees. Employees who are active with more than 5 years of service are highlighted in green. It runs on **phones, tablets and desktops** (iOS, Android, macOS, Chrome), in light and dark mode.

- **Stack:** Flutter (stable 3.50+, Dart 3.14+), cubits (`flutter_bloc`), `dio`, `get_it`, `flutter_secure_storage`, and my [corextra](https://pub.dev/packages/corextra) package.
- **Part of:** [the Employee Management project](../README.md). It needs the API from [../backend](../backend/README.md) running.

## Contents

1. [Run it](#run-it)
2. [What's in the app](#whats-in-the-app)
3. [How it works, in short](#how-it-works-in-short)
4. [Where things are](#where-things-are)
5. [Configuration](#configuration)
6. [Tests](#tests)
7. [More docs](#more-docs)

## Run it

**1. Start the API** (in another terminal):

```bash
cd backend && composer setup && composer dev
```

(`composer setup` only the first time.)

**2. Run the app:**

```bash
cd frontend
flutter pub get
flutter run -d chrome      # or: -d macos, an iOS simulator, an Android emulator
```

**3. Sign in** with `admin@example.com` / `password`. In debug builds the form is already filled in, so just tap **Sign in**.

The app finds the API on its own on Chrome, macOS, the iOS simulator and the Android emulator. A real phone needs one extra step: see **[docs/running.md](docs/running.md)**, which covers every device and VS Code.

**From VS Code:** open the project folder, go to **Run and Debug**, pick **full stack (backend + frontend)**, and press ▶. It starts the API and the app together.

## What's in the app

| Screen | What you can do |
| --- | --- |
| **Splash** | Checks the saved sign-in with the API and goes straight in. If the server can't be reached: a clear message and **Retry** |
| **Login** | Email and password. Wrong details show under the email; a non-admin gets "Only admins can use this app."; an expired session says so |
| **Dashboard** | A greeting, 4 stat cards (total, active, long service, inactive), department bars, the longest-serving people (**View all**), recent joiners |
| **Employees** | Search, filter chips (All · Long service · Active · Inactive), sort, Refresh / pull to refresh. A **table** on wide screens, **rows** on phones. Tap anyone for details |
| **Details** | Every field, copy the email, **Edit** and **Delete** |
| **Add / Edit** | A dialog on wide screens, a full page on phones. Checked as you type and again by the server; asks before discarding changes |
| **Delete** | Asks first, then removes the row |
| **Theme** | System, Light or Dark; remembered |

**The highlight:** green tint, green border, a green bar on the edge **and** a "5+ yrs" badge, so it never depends on colour alone. The app **never works out** the 5-year rule itself: it shows the API's `is_highlighted`.

**Every screen has every state:** a shimmering skeleton while loading, a clear error with **Retry**, an empty state with a way out, and a snackbar after each save.

**One app, three layouts**, by window width:

| Width | Navigation |
| --- | --- |
| under 600 px (phones) | Bottom bar; Theme and account in the top bar |
| 600–1199 px (tablets) | Icon rail on the side |
| 1200 px and up (desktops) | Sidebar with the logo, Theme and the account |

## How it works, in short

```text
Page ──▶ Cubit ──▶ Repo ──▶ DataSource ──▶ api (Dio) ──▶ Laravel API
(UI)    (logic,   (interface   (one API      + AppInterceptor
         states)   + impl)      call each)     token + messages
```

- **Which screen shows** is decided by one cubit, `AuthCubit`: Splash while checking → Login when signed out → Home when signed in. There is no router, because the app is only ever in one of those three places.
- **The token** is saved by `AppStorage` in the device's secure storage (Keychain on iOS/macOS, Keystore on Android). One interceptor, `AppInterceptor` (the zero_40 pattern), adds it to every request, keeps it after sign-in and gives every error its message. If the server answers `401`, the token is deleted and Login shows "Your session has expired".
- **Lists update in place:** after a save, the list takes the employee the server sent back (with its new highlight); after a delete it drops the row. No full reload.

The full walkthrough (start-up, sign-in, saving, errors, layouts): **[docs/how-it-works.md](docs/how-it-works.md)**.

## Where things are

The app is split **by feature**, then by layer (the zero_40 structure):

```text
frontend/lib/
├── main.dart                 # registers dependencies, starts App
├── app.dart                  # theme + AuthCubit; Splash / Login / Home
├── injection_container.dart  # get_it: each feature's registrations
├── core/
│   ├── config/               # config.dart (settings), dio.dart (the one HTTP client)
│   ├── model/                # EmployeeModel, EmployeeInput, UserModel
│   └── enum/                 # filters and sort orders
├── feature/
│   ├── auth/                 # splash, login, the token
│   ├── home/                 # the shell: bottom bar / rail / sidebar
│   ├── employee/             # dashboard, list, details, add / edit / delete
│   └── theme/                # System / Light / Dark
└── shared/                   # theme colours, text styles, spacing, reusable widgets, helpers
```

Each feature has the same three folders:

| Folder | Holds | Laravel comparison |
| --- | --- | --- |
| `domain/` | Abstract repo and data source: *what* the feature can do | `Contracts/` |
| `data/` | Their implementations: the API calls | `Repositories/` |
| `presentation/` | `cubit/` (logic and states), `page/` (screens), `widget/` (pieces of screens) | Services + controllers |

| I want to… | Go to |
| --- | --- |
| Change how an employee row looks | `lib/feature/employee/presentation/widget/employee_list_page/` |
| Change the dashboard | `lib/feature/employee/presentation/widget/employee_dashboard_page/` |
| Change a form check or its message | the form's widget (`login_form.dart`, `employee_form_fields.dart`), built from corextra's `FormValidators` |
| Change an error message | `lib/shared/utils/dio/dio_interceptors.dart` (API errors), `lib/shared/utils/exception/error_handler.dart` (the rest) |
| Change colours (incl. the green) | `lib/shared/theme/` |
| Add a field from the API | `lib/core/model/employee/employee_model.dart` |
| Change the API address | `--dart-define=API_BASE_URL=…` (see below) |

The full conventions are in [AGENTS.md](AGENTS.md).

## Configuration

Settings are passed when building, with `--dart-define`; `lib/core/config/config.dart` is the only file that reads them.

| Setting | Default | Meaning |
| --- | --- | --- |
| `API_BASE_URL` | `http://127.0.0.1:8000/api` (Android emulator: `http://10.0.2.2:8000/api`) | Where the API is |
| `DEVTOOLS` | off | `true` shows a floating network inspector (every request and response). Debug builds only |

**Debug builds only:** the login form starts filled with the demo admin. Release builds don't include it.

## Tests

```bash
flutter analyze && flutter test     # 165 unit and widget tests, about 10 seconds
```

| Kind | Where | What it checks |
| --- | --- | --- |
| **Unit: logic** | `test/` | Models, cubits, form checks, error messages, display text, token storage |
| **Unit: API** | `test/…/data/` | Each API call against a fake server: method, path, body, reading the response |
| **Widget** | `test/…/presentation/` | Every screen and state at phone, tablet and desktop widths, and at 200% text size |
| **Automated** | `integration_test/` | The whole app against the real API, the way a user clicks through it |

The automated test needs the API, so run it from the project root: `scripts/test.sh e2e` (it starts a throwaway API for you). Or in VS Code: **Run and Debug → automated tests (full app)**.

## More docs

| Doc | Read it for |
| --- | --- |
| [docs/running.md](docs/running.md) | Running on Chrome, macOS, iOS, Android (emulator and real phone), every VS Code configuration, and fixes for common problems |
| [docs/how-it-works.md](docs/how-it-works.md) | What happens at start-up, sign-in, saving, errors and sign-out, step by step |
| [AGENTS.md](AGENTS.md) | Conventions for anyone changing the code |
| [../docs/spec.md](../docs/spec.md) | The contract: screens, states, tests |
