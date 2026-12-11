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
- **`corextra`** (my own package): `CorextraJsonModel` for models, `CorextraDataClass` for state equality, `FormValidators` for every form check (with the spec §4 wording passed as `message:`), `isStringEmpty`, `debugLog`, responsive breakpoints, `FadeSlideTransition`, `DioErrorHandler`, the network logger and the DevTools overlay. Check it before writing a helper.
- **`lucide_icons_flutter`** for every icon.
- **`flutter_secure_storage`** for the sign-in token: the platform's secret store (Keychain on iOS/macOS, Keystore-backed on Android, WebCrypto on web), which an app can't get right in 30 lines. On macOS it uses the login keychain (`usesDataProtectionKeychain: false`), so no Keychain entitlement or signing team is needed. The theme stays in `shared_preferences`: it isn't a secret.
- **`shared_preferences`** (by the Flutter team) to save the theme choice on the device: one API over four different native stores (iOS/macOS settings, Android settings, browser `localStorage`). We use its `SharedPreferencesWithCache`, read once at startup so the first frame already has the right theme.
- Dev: `flutter_test`, `bloc_test`, `shared_preferences_platform_interface` (an in-memory store for the storage tests).
- **`pull_to_refresh`** (as zero_40): `SmartRefresher` gives pull down to refresh and pull up for the next page of 20. Use its `CustomHeader` / `CustomFooter` only (`EmployeeListHeader`, `EmployeeListFooter`): its Material headers look up Flutter's `MaterialLocalizations`, which `material_ui`'s `MaterialApp` doesn't provide, and crash.
- **`device_preview`** (the zero_40 fork, pinned to a commit): `DevicePreview.enable(enabled: kDebugMode)` in `main.dart`; pick any device from its tab in Flutter DevTools. Off and inert in release.
- Not used: `equatable` (corextra's `CorextraDataClass` does the same job), code generation.

## Layout

```text
frontend/lib/
├── main.dart                     # AppStorage.init(), AppConfig.token from storage, initDependencies(), runApp(App)
├── app.dart                      # ThemeCubit + AuthCubit + MaterialApp; _AuthGate: Splash / Login / Home; sign-out closes dialogs and snackbars
├── injection_container.dart      # `sl` (get_it) + initDependencies(): calls each feature's init<Name>Injection(sl)
├── core/
│   ├── config/
│   │   ├── config.dart           # AppConfig: API_BASE_URL, DEVTOOLS (the only String.fromEnvironment), token (in memory)
│   │   └── dio.dart              # `api`: the one Dio client (base URL, timeouts, Accept: JSON, AppInterceptor, logger)
│   ├── model/
│   │   ├── employee/employee_model.dart     # EmployeeModel with CorextraJsonModel
│   │   ├── employee/employee_input.dart     # The add / edit body (value equality = "has the form changed?")
│   │   └── user/user_model.dart             # UserModel: id, name, email, role
│   └── enum/employee/            # employee_filter.dart (All · Long service · Active · Inactive), employee_sort.dart
├── feature/auth/
│   ├── auth_injection.dart                          # AuthCubit (one for the app), repo, data source
│   ├── domain/param/log_in_param.dart               # the sign-in body: email, password
│   ├── domain/data_source/auth_data_source.dart     # login, autoLogin (GET auth/me), logout
│   ├── domain/repo/auth_repo.dart                   # the same three, for the cubit
│   ├── data/                                        # their implementations (the repo passes calls through)
│   └── presentation/
│       ├── cubit/auth_cubit.dart  # autoLogin, login, logout, sessionEnded; states: Initial · AutoLoginFailure · LoggedOut(message) · Loading · Failure(fieldErrors) · Success(user)
│       ├── page/splash_page.dart  # starts autoLogin; Retry when it can't reach the server
│       ├── page/login_page.dart
│       └── widget/login_page/ # login_form.dart, login_brand_panel.dart (wide screens)
├── feature/home/
│   └── presentation/
│       ├── page/home_page.dart    # provides the employee cubits once; HomeShell picks bottom bar / rail / sidebar by width
│       └── widget/                # home_destination.dart, home_rail.dart, account_menu.dart (Sign out)
├── feature/theme/                 # theme_injection, ThemeCubit (saved through AppStorage), ThemeMenu
├── feature/employee/
│   ├── employee_injection.dart
│   ├── domain/                    # data_source + repo (abstract): get, add, update, delete
│   ├── data/                      # implementations; endpoint paths at the top
│   └── presentation/
│       ├── cubit/employee_list/   # query (search, filter, sort), page 1, loadMore, refresh, upsert, delete
│       ├── cubit/employee_summary/ # GET employees/summary: Dashboard, stat cards, chip counts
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
    │   ├── dio/dio_interceptors.dart          # AppInterceptor: Bearer token, keeps the sign-in token, ends the session on 401/403, error messages
    │   ├── dio/dio_extras.dart                # DioExtras.endSession: forget the token, AuthCubit → Login
    │   ├── storage/app_storage.dart           # AppStorage: token (secure storage), theme (shared_preferences); keys in local_storage.dart
    │   ├── exception/error_handler.dart        # ErrorKind + kindOf / getErrorMessage / fieldErrors (422)
    │   ├── extension/                          # response_extensions (extractListData / extractMapData), motion_extension
    │   └── responsive/content_layout.dart      # gutters + 1/2 tile columns for a width
    └── widgets/                  # app_bar/ (PageAppBar), brand/ (BrandMark), animation/, loading/, responsive/, ui_states/ (empty, error, message banner)
```

## Layer rules

- **Models** (`core/model/<domain>/`) use `CorextraJsonModel`: one typed getter per field (`String? get name => read('name');`); corextra converts the type and returns null for a missing or bad value instead of crashing. Never cast. A constructor that fills `json` exists only for building models in code (tests). Equality is corextra's default (the whole JSON), so a refresh with changed data always redraws.
- **Data source impl:** the endpoint path is a constant at the top; parse the response in the method with `response.extractListData()`, which reads `data` from the API's `{"status", "message", "data"}` envelope. It throws `FormatException` for any other shape, so a broken response shows an error, never a silently empty list. Error messages are set in one place, `AppInterceptor`: the API's `message` as is, except `401` (session expired), `429` (a friendlier wait message), `5xx` (never the server's details) and no answer at all (corextra's `DioErrorHandler`).
- **Repo / data source methods** keep the zero_40 shape `try { ... } catch (e) { rethrow; }`: errors travel up to the cubit.
- **Cubits** catch errors and emit `Failure(error: e)`; the UI shows `ErrorStateWidget(error: ...)`, which picks the icon from `ErrorHandler.kindOf(error)` and the text from `ErrorHandler.getErrorMessage(error)` (spec §5 table). States are a `sealed` class with `CorextraDataClass` for value equality. One cubit per piece of state: the paged list (with its query) and the summary are separate cubits.
- **DI lifetimes:** data sources and repos are `registerLazySingleton` against their abstract types. `AuthCubit` is a `registerLazySingleton` too (as in zero_40), so `DioExtras` can sign out from the interceptor; `App` provides it with `BlocProvider.value`. Other cubits are `registerFactory`: `ThemeCubit` is created once by `App`; `HomePage` provides the employee list and summary cubits once, shared by Dashboard and Employees, so switching tabs never reloads; `EmployeeFormCubit` belongs to its form route and goes when it closes.
- **The session (zero_40 style):** `main()` opens `AppStorage` and reads the saved token into `AppConfig.token`. `AppInterceptor` sends it as `Authorization: Bearer`, keeps the token a sign-in answer carries (memory and secure storage), and on a `401` or `403` for the token in use calls `DioExtras.endSession`: the token is forgotten, then `AuthCubit` shows Login with the reason ("Your session has expired. Please sign in again." or the API's "Only admins can use this app."). A request that fails after a newer sign-in never ends the new session. A network error on launch never signs anyone out: the splash offers Retry and keeps the token. Admin-only is enforced by the API; the app only shows what the API allows.
- **Paging:** 20 per page. Search, filter and sort go to the server (`EmployeeQueryParam`) and start again at page 1; search waits 350 ms after typing stops; an answer for an older query is dropped.
- **Writes:** edit replaces the employee in place (`upsert`), delete drops the row and the total, add reloads page 1 (where it lands depends on the sort); each then refreshes the summary. The highlight always comes from the server's answer.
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
- **Refresh:** pull to refresh and the app bar button both call `refreshEmployees()`: the list stays on screen, the spinner shows for at least `kMinBusy` (0.6 s) so a fast local answer is still seen, then a snackbar says "Employee list updated." or explains the failure.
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
- **Cubits** (`bloc_test`, `FakeEmployeeRepo` in `test/helpers/employee_fixtures.dart`: it answers pages and summaries in turn and records every request; in-memory `AppStorage` via `test/helpers/storage.dart`): list loading → success / failure, loadMore (appends, stops at the last page, skips duplicates, a failure returns the error), filter / sort / debounced search ask for page 1, a late answer is ignored, refresh, upsert, delete (total − 1); summary load, Retry, refresh keeps the numbers; theme starts from the saved choice, saves a new one, keeps it when saving fails.
- **Storage:** `AppStorage` against in-memory stores (`test/helpers/storage.dart`): the token reads back, is removed, survives a launch; the theme reads System when nothing or an unknown value is saved, and a saved choice survives the next launch.
- **Errors:** `ErrorHandler` gives each cause in spec §5 its kind and message, and never shows raw exception text.
- **Sign-in:** `AppInterceptor` with a fake HTTP adapter (Bearer header, keeps the sign-in token, 401 and 403 end the session, a 401 without a token or for an old token doesn't, the message for each failure); `AuthDataSourceImpl` against `FakeApiServer`; `AuthCubit` with a fake repo (auto-login: no token, valid, rejected, offline keeps the token; login, 422 by field; logout forgets the token); the login page (field checks, 422 under email, 403 banner, expired notice, spinner, split screen, 200% text).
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
