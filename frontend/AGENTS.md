# Frontend — agent notes

The Flutter app for Employee Management (package `employee_management`). It runs on iOS, Android, web and macOS; the demo targets the iOS simulator, macOS and Chrome. Read [../AGENTS.md](../AGENTS.md) first (principles, git rules); this file adds frontend conventions.

## Architecture: the zero_40 feature structure

The app follows the **structure I use at MVP in the zero_40_flutter app**: features in `lib/feature/<name>/` with `domain/` (abstract data source + repo), `data/` (their implementations) and `presentation/` (cubit, page, widget); models in `lib/core/model/`, built on corextra's `CorextraJsonModel`. It keeps that shape and drops what this app doesn't need (tenants, router, i18n, analytics).

Data flows one way: **Page → Cubit → Repo → DataSource → `api` (Dio) → Laravel**.

Four features: **auth** (splash, login, the token), **home** (the signed-in shell: bottom bar, rail or sidebar), **employee** (dashboard, list, details, add / edit / delete) and **theme**. Which screen shows is decided by the sign-in state alone (`AuthCubit` in `app.dart`): Splash while the saved token is checked, Login when signed out, Home when signed in. No router: the app has one place to be at a time.

## Stack

- **Flutter** (stable) and Dart 3. Material lives in the `material_ui` package; import `package:material_ui/material_ui.dart`. `flutter analyze` must stay clean.
- **`flutter_bloc`**: Cubits only, no `Bloc` event classes.
- **`get_it`** for dependency injection.
- **`dio`** for HTTP, through the one `api` client in `lib/core/config/dio.dart`.
- **`corextra`** (my own package): `CorextraJsonModel` for models, `CorextraDataClass` for state equality, responsive breakpoints, `FadeSlideTransition`, `DioErrorHandler`, the network logger and the DevTools overlay. Check it before writing a helper.
- **`lucide_icons_flutter`** for every icon.
- **`flutter_secure_storage`** for the sign-in token: the platform's secret store (Keychain on iOS/macOS, Keystore-backed on Android, WebCrypto on web), which an app can't get right in 30 lines. On macOS it uses the login keychain (`usesDataProtectionKeychain: false`), so no Keychain entitlement or signing team is needed. The theme stays in `shared_preferences`: it isn't a secret.
- **`shared_preferences`** (by the Flutter team) to save the theme choice on the device: one API over four different native stores (iOS/macOS settings, Android settings, browser `localStorage`). We use its `SharedPreferencesWithCache`, read once at startup so the first frame already has the right theme.
- Dev: `flutter_test`, `bloc_test`, `shared_preferences_platform_interface` (an in-memory store for the theme tests).
- Not used: `device_preview` (3.0.0 doesn't compile for web on this Flutter version, and Chrome is a demo target), `equatable` (corextra's `CorextraDataClass` does the same job), code generation.

## Layout

```text
frontend/lib/
├── main.dart                     # await initDependencies(), then runApp(App)
├── app.dart                      # ThemeCubit + AuthCubit + MaterialApp; _AuthGate: Splash / Login / Home; sign-out closes dialogs and snackbars
├── injection_container.dart      # `sl` (get_it) + initDependencies(): calls each feature's init<Name>Injection(sl)
├── core/
│   ├── config/
│   │   ├── config.dart           # AppConfig: API_BASE_URL, DEVTOOLS; the only String.fromEnvironment
│   │   └── dio.dart              # `api`: the one Dio client (base URL, timeouts, Accept: JSON, logger)
│   ├── model/
│   │   ├── employee/employee_model.dart     # EmployeeModel with CorextraJsonModel
│   │   ├── employee/employee_input.dart     # The add / edit body (value equality = "has the form changed?")
│   │   └── user/user_model.dart             # UserModel: id, name, email, role
│   └── enum/employee/            # employee_filter.dart (All · Long service · Active · Inactive), employee_sort.dart
├── feature/auth/
│   ├── auth_injection.dart                          # registers AuthSession (one), adds AuthInterceptor to `api`
│   ├── domain/data_source/                          # auth_remote_data_source (login, me, logout), auth_local_data_source (token)
│   ├── domain/repo/auth_repo.dart                   # restoreSession, signIn, signOut, sessionExpired
│   ├── data/session/auth_session.dart               # the token in memory + an `expired` stream
│   ├── data/session/auth_interceptor.dart           # sends `Authorization: Bearer`; a 401 for a request with a token → expire()
│   ├── data/data_source_impl/                       # API calls; flutter_secure_storage (key `auth_token`)
│   ├── data/repo_impl/auth_repo_impl.dart           # 401 on restore deletes the token; network errors keep it
│   └── presentation/
│       ├── cubit/auth/        # AuthCubit (app-wide): Checking · CheckFailed · SignedOut(message) · SignedIn(user)
│       ├── cubit/login/       # LoginCubit: Idle · Submitting · Success · Failure (fieldErrors)
│       ├── page/splash_page.dart, page/login_page.dart
│       └── widget/login_page/ # login_form.dart, login_brand_panel.dart (wide screens)
├── feature/home/
│   └── presentation/
│       ├── page/home_page.dart    # provides the employee cubits once; HomeShell picks bottom bar / rail / sidebar by width
│       └── widget/                # home_destination.dart, home_rail.dart, account_menu.dart (Sign out)
├── feature/theme/                 # theme_injection, ThemeRepo (shared_preferences), ThemeCubit, ThemeMenu
├── feature/employee/
│   ├── employee_injection.dart
│   ├── domain/                    # data_source + repo (abstract): get, add, update, delete
│   ├── data/                      # implementations; endpoint paths at the top
│   └── presentation/
│       ├── cubit/employee_list/   # load, refresh, upsert (after add / edit), delete
│       ├── cubit/employee_filter/ # chip, search text, sort
│       ├── cubit/employee_form/   # save(input, id?): Idle · Saving · Saved(employee) · Failure (fieldErrors)
│       ├── extension/employee_display_extension.dart   # how fields read on screen ("Joined 9 Aug 2019", "7 years")
│       ├── page/employee_dashboard_page.dart           # greeting, 4 stat cards, departments, long service, recent joiners
│       ├── page/employee_list_page.dart                # header (sort, refresh, Add) or FAB on phones + state switch
│       └── widget/
│           ├── employee_actions.dart        # addEmployee / editEmployee / deleteEmployee: form or confirm → cubit → snackbar
│           ├── employee_form/               # showEmployeeForm (dialog ≥ 600 px, full page below), the six fields
│           ├── employee_dashboard_page/     # dashboard_content, dashboard_card, department_card, long_service_card, recent_joiners_card, skeleton
│           └── employee_list_page/          # toolbar, tiles, table (row ⋮ menu: Edit, Delete), details (Edit, Delete), skeleton
└── shared/
    ├── constant/constants.dart   # spacing (kHeight8…), radii, max width, durations
    ├── text_styles/              # AppText (regular, medium, semiBold, bold) + AppFontSize
    ├── theme/                    # AppColors, AppTheme (light/dark, Material 3), HighlightColors (the green)
    ├── utils/
    │   ├── exception/error_handler.dart        # ErrorKind + kindOf / getErrorMessage / fieldErrors (422)
    │   ├── extension/                          # response_extensions (extractListData / extractMapData), motion_extension
    │   ├── responsive/content_layout.dart      # gutters + 1/2 tile columns for a width
    │   └── validation/validators.dart          # form checks with the spec §4 messages
    └── widgets/                  # app_bar/ (PageAppBar), brand/ (BrandMark), animation/, loading/, responsive/, ui_states/ (empty, error, message banner)
```

## Layer rules

- **Models** (`core/model/<domain>/`) use `CorextraJsonModel`: one typed getter per field (`String? get name => read('name');`); corextra converts the type and returns null for a missing or bad value instead of crashing. Never cast. A constructor that fills `json` exists only for building models in code (tests). Equality is corextra's default (the whole JSON), so a refresh with changed data always redraws.
- **Data source impl:** the endpoint path is a constant at the top; parse the response in the method with `response.extractListData()`, which reads `data` from the API's `{"status", "message", "data"}` envelope. It throws `FormatException` for any other shape, so a broken response shows an error, never a silently empty list. Error responses carry `message`, which `ErrorHandler` shows as is (except `429`, which gets a friendlier wait message).
- **Repo / data source methods** keep the zero_40 shape `try { ... } catch (e) { rethrow; }`: errors travel up to the cubit.
- **Cubits** catch errors and emit `Failure(error: e)`; the UI shows `ErrorStateWidget(error: ...)`, which picks the icon from `ErrorHandler.kindOf(error)` and the text from `ErrorHandler.getErrorMessage(error)` (spec §5 table). States are a `sealed` class with `CorextraDataClass` for value equality. One cubit per piece of state: the list request and the filter are separate cubits.
- **DI lifetimes:** data sources and repos are `registerLazySingleton` against their abstract types; `AuthSession` is the one `registerSingleton` (the interceptor and the repo must share it). Cubits are `registerFactory`. `ThemeCubit` and `AuthCubit` are app-wide: `App` provides them above `MaterialApp`, so every route and dialog sees them. `HomePage` provides the employee list and filter cubits once, shared by Dashboard and Employees, so switching tabs never reloads. `LoginCubit` and `EmployeeFormCubit` belong to their page or form route and go when it closes.
- **The session:** the token is kept in secure storage (to survive restarts) and in `AuthSession` (for the interceptor). A `401` on a request that carried a token ends the session: the token is deleted, then `AuthCubit` shows Login with "Your session has expired. Please sign in again." A network error on launch never signs anyone out: the splash offers Retry and keeps the token. Admin-only is enforced by the API; the app only shows what the API allows.
- **Writes update in place:** after add or edit the list takes the employee the server returned (`upsert`), after delete it drops the row; no full reload, and the highlight always comes from the server's answer.
- **`isHighlighted` comes from the API.** The app never recomputes the 5-year rule. Counting or filtering by it is fine.
- **Widgets** never call Dio or `sl`; only pages, `App`, and the form route (`EmployeeForm`) read `sl` to create cubits.
- **Across features:** a feature may show another feature's presentation widget or read its app-wide cubit (Home shows `ThemeMenu` and reads `AuthCubit` for the account), never use its data layer.
- **After an `await`, never touch `context`:** flows like `deleteEmployee` read the cubit and `ScaffoldMessenger` first. Edit / Delete from the details sheet close the sheet, then run on the page's context, which holds the list.

## UI rules (user-friendly, responsive, attractive, animated)

- **Shell:** below 600 px a `NavigationBar` and the page's app bar carries Theme and the account; 600–1199 px a `NavigationRail`; from 1200 px the rail extends into a sidebar with the brand, Theme and the account at the foot. Login splits into a brand panel and the form from 840 px.
- **Login in debug:** `LoginForm.initState` fills in the seeded demo admin under `if (kDebugMode)` (the zero_40 prefill); release builds drop it.
- **Forms:** check on Save, then as the user types; show the server's `422` under the matching field and other failures in a `MessageBanner`; a spinner in the button while saving; `PopScope` asks "Discard changes?" before losing edits; destructive actions confirm with a red button.
- **Page shape:** a `PageAppBar` (title and actions, aligned to the content gutters) stays through every state; below it a shimmering skeleton of the real layout while loading (`SkeletonShimmer`, not a lone spinner), then the content, an empty view, or an error view with **Retry**. Switch between states with corextra's `FadeSlideTransition`.
- **Content:** stat cards, a search-and-filter toolbar pinned with `PinnedHeaderSliver`, a results line with the legend, then the employees. Tapping one opens `showEmployeeDetails()` from the loaded data (no extra request).
- **Refresh:** pull to refresh and the app bar button both call `refreshEmployees()`: the list stays on screen and a snackbar explains a failure.
- **Responsive:** a table from 1024 px, two tile columns from 768 px, one below (corextra breakpoints), content capped at 1200 and centred, app bar aligned to the same gutters. Use the width you get (`LayoutBuilder`), never device or platform checks. Lists are built lazily. Narrow stat cards switch to a compact form; chips scroll sideways edge to edge on phones.
- **Highlight:** green tint, green border, a green bar on the leading edge **and** a "5+ yrs" badge with an icon, so colour is never the only signal. The green comes from `HighlightColors` (a theme extension), so it is right in light and dark mode, with 4.5:1 text contrast.
- **Theme:** System by default (follows the device, live), Light or Dark from the app bar's `ThemeMenu`; the choice is saved and the app cross-fades (`themeAnimationStyle`, none when reducing motion).
- **Motion:** rows fade and rise in, staggered; counts count up; surfaces animate their colour; ink ripple and hover on every tappable row. Durations 150–350 ms from `constants.dart`. `context.motion(...)` returns zero when the OS asks to reduce motion.
- **Accessibility:** tap targets at least 48 dp, one `Semantics` label per employee from `semanticsLabel` ("Asha Rao. Engineering Manager · Engineering. Joined 9 Aug 2019. 7 years of service. Active. Long-service highlight."), a live region for the results count, text that wraps instead of clipping at large text sizes. Never put a `LayoutBuilder` inside `AdaptiveRow` (its `IntrinsicHeight` can't measure one): measure in the parent.
- **Rows:** `EmployeeSurface` lays its tap layer *over* the content so the whole card reacts. A control inside a row (the table's ⋮ menu) must go in its `trailing` slot, which sits above that layer and keeps its own screen-reader button.
- **Look:** colours from `Theme.of(context).colorScheme` or `HighlightColors`, text from `AppText` (leave the colour out to inherit the theme's), icons from `LucideIcons`. No hard-coded colours or Material `Icons.*` in features.

## Configuration

- `AppConfig.apiBaseUrl` reads `--dart-define=API_BASE_URL=...`. Default: `http://127.0.0.1:8000/api`, or `http://10.0.2.2:8000/api` on Android (the emulator's address for the host computer). A trailing `/` is added so paths like `employees` land after `api/`.
- A real Android phone can't use `10.0.2.2`: run `adb reverse tcp:8000 tcp:8000` and pass `API_BASE_URL=http://127.0.0.1:8000/api`. The VS Code configurations (`.vscode/launch.json`) do both for every frontend run.
- `--dart-define=DEVTOOLS=true` shows corextra's network inspector in debug builds.
- Local `http://` is allowed for development: Android debug `usesCleartextTraffic`, iOS `NSAllowsLocalNetworking`, macOS `com.apple.security.network.client`.
- Chrome: the backend allows any origin for `api/*` (Laravel's default CORS config).

## Code style (frontend)

- **Small widgets.** Extract a widget class when a `build` gets long; classes, not helper methods that return widgets. One public class per file, named after it.
- Put a widget next to its only user (`widget/<page_name>/`); move it to `shared/widgets/` once a second feature needs it.
- **`const` constructors** wherever possible; **package imports** (`package:employee_management/...`).
- Use `defaultTargetPlatform` / `kIsWeb`, never `dart:io`'s `Platform` (it throws on web).

## Tests

- `test/` mirrors `lib/`: unit tests (logic and API) and widget tests, all with fakes. `integration_test/` is the automated layer: the real app against a real API (spec §7).
- **API calls:** each data source against `FakeApiServer` (`test/helpers/fake_api_server.dart`), plugged into the one `api` client as its `httpClientAdapter`: method, path, body, envelope parsing, errors passed up. **Token storage:** `FlutterSecureStorage.setMockInitialValues`.
- **Automated (`integration_test/`):** `app_test.dart` holds the journeys (sign in, session across restarts, employee lifecycle, phone window); `helpers/app_robot.dart` drives the app by on-screen labels and waits for real answers (`waitFor`, never a fixed delay). Each journey starts signed out and makes its own data (a unique name and email), so the order doesn't matter. Run with `scripts/test.sh e2e`: it seeds a throwaway SQLite file and serves it on port 8001.
- **Model:** `EmployeeModel.fromJson` reads the spec §4 shape; bad values read as null/defaults. **Envelope:** `extractListData` reads `data`; any other shape throws.
- **Cubits** (`bloc_test`, fake `EmployeeRepo` / `FakeThemeRepo`): loading → success, loading → failure, refresh keeps the list on failure; filter, search and sort; theme starts from the saved choice, saves a new one, keeps it when saving fails.
- **Theme storage:** `ThemeRepoImpl` against shared_preferences' in-memory store: nothing saved or an unknown value → System, a saved choice survives the next launch.
- **Errors:** `ErrorHandler` gives each cause in spec §5 its kind and message, and never shows raw exception text.
- **Sign-in:** `AuthRepoImpl` against fake data sources (no token, valid, 401 deletes, offline keeps, sign out offline, expiry once); `AuthInterceptor` with a fake HTTP adapter (Bearer header, 401 with and without a token); `AuthCubit` and `LoginCubit`; the login page (field checks, 422 under email, 403 banner, expired notice, spinner, split screen, 200% text).
- **Widgets:** the tile and the table row each show the badge and green border only when highlighted, and open the details on tap; the list page covers loading, error → Retry, 429, filters, sort, details, Refresh, no matches (naming the search), empty, and 200% text at phone, tablet and desktop widths.
- **Add, edit, delete:** through the real page with a fake repo: field checks, body sent, 422 under its field, discard prompt, edit from the row menu, delete with confirm, a failed delete keeps the row, full-screen form on phones, 200% text in the form.
- **Shell and dashboard:** bottom bar / rail / sidebar by width, switching destinations, View all → Long service, Sign out, department bars visible, 200% text at three widths. Tests that open the form register `EmployeeFormCubit` in `sl` and `sl.reset()` after.
- `flutter analyze` clean and `flutter test` green before a phase is ticked.

## Anti-patterns (rejected)

- Recomputing the 5-year rule in Dart.
- Trusting the app to enforce admin-only; storing the token in `shared_preferences`.
- A `PopupMenuItem` with a `null` value for an action (it counts as dismissing the menu).
- A button inside `EmployeeSurface`'s content: the tap layer covers it. Use `trailing`.
- Dio or `sl` in widgets; a second `Dio()` instead of `api`.
- `String.fromEnvironment` outside `core/config/config.dart`.
- `as` casts or raw `json['x']` reads in models; models inside a feature folder.
- A second HTTP client, state-management library or DI container; code generation.
- Material `Icons.*`, inline colours, device or platform checks for layout, fixed widths that break on small screens.
- Animations that ignore "reduce motion" or delay the user's next action.
