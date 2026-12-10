# Frontend — agent notes

The Flutter app for Employee Management (package `employee_management`). It runs on iOS, Android, web and macOS; the demo targets the iOS simulator, macOS and Chrome. Read [../AGENTS.md](../AGENTS.md) first (principles, git rules); this file adds frontend conventions.

## Architecture: the zero_40 feature structure

The app follows the **structure I use at MVP in the zero_40_flutter app**: features in `lib/feature/<name>/` with `domain/` (abstract data source + repo), `data/` (their implementations) and `presentation/` (cubit, page, widget); models in `lib/core/model/`, built on corextra's `CorextraJsonModel`. It keeps that shape and drops what this one-screen app doesn't need (tenants, router, i18n, analytics).

Data flows one way: **Page → Cubit → Repo → DataSource → `api` (Dio) → Laravel**.

## Stack

- **Flutter** (stable) and Dart 3. Material lives in the `material_ui` package; import `package:material_ui/material_ui.dart`. `flutter analyze` must stay clean.
- **`flutter_bloc`**: Cubits only, no `Bloc` event classes.
- **`get_it`** for dependency injection.
- **`dio`** for HTTP, through the one `api` client in `lib/core/config/dio.dart`.
- **`corextra`** (my own package): `CorextraJsonModel` for models, `CorextraDataClass` for state equality, responsive breakpoints, `FadeSlideTransition`, `DioErrorHandler`, the network logger and the DevTools overlay. Check it before writing a helper.
- **`lucide_icons_flutter`** for every icon.
- **`shared_preferences`** (by the Flutter team) to save the theme choice on the device: one API over four different native stores (iOS/macOS settings, Android settings, browser `localStorage`). We use its `SharedPreferencesWithCache`, read once at startup so the first frame already has the right theme.
- Dev: `flutter_test`, `bloc_test`, `shared_preferences_platform_interface` (an in-memory store for the theme tests).
- Not used: `device_preview` (3.0.0 doesn't compile for web on this Flutter version, and Chrome is a demo target), `equatable` (corextra's `CorextraDataClass` does the same job), code generation.

## Layout

```text
frontend/lib/
├── main.dart                     # await initDependencies(), then runApp(App)
├── app.dart                      # ThemeCubit + MaterialApp: themes and themeMode, keyboard dismiss, DevTools overlay, home page
├── injection_container.dart      # `sl` (get_it) + initDependencies(): calls each feature's init<Name>Injection(sl)
├── core/
│   ├── config/
│   │   ├── config.dart           # AppConfig: API_BASE_URL, DEVTOOLS; the only String.fromEnvironment
│   │   └── dio.dart              # `api`: the one Dio client (base URL, timeouts, Accept: JSON, logger)
│   ├── model/employee/employee_model.dart   # EmployeeModel with CorextraJsonModel
│   └── enum/employee/
│       ├── employee_filter.dart             # All · Long service · Active · Inactive
│       └── employee_sort.dart               # Name A–Z · Longest service · Newest first
├── feature/theme/
│   ├── theme_injection.dart                         # initThemeInjection(sl): opens the settings store before the first frame
│   ├── domain/repo/theme_repo.dart                  # abstract class: savedMode, saveMode()
│   ├── data/repo_impl/theme_repo_impl.dart          # shared_preferences, key `theme_mode`; unknown value → System
│   └── presentation/
│       ├── cubit/theme_cubit.dart                   # Cubit<ThemeMode>: starts from the saved choice
│       └── widget/theme_menu.dart                   # app bar menu: System · Light · Dark
├── feature/employee/
│   ├── employee_injection.dart                      # initEmployeeInjection(sl)
│   ├── domain/
│   │   ├── data_source/employee_data_source.dart    # abstract class
│   │   └── repo/employee_repo.dart                  # abstract class (what cubits depend on)
│   ├── data/
│   │   ├── data_source_impl/employee_data_source_impl.dart  # API call; endpoint path at the top
│   │   └── repo_impl/employee_repo_impl.dart
│   └── presentation/
│       ├── cubit/employee_list/    # EmployeeListCubit + state (Initial/Loading/Success/Failure)
│       ├── cubit/employee_filter/  # EmployeeFilterCubit + state (chip, search text, sort)
│       ├── extension/employee_display_extension.dart   # how fields read on screen ("Joined 9 Aug 2019", "7 years")
│       ├── page/employee_list_page.dart                # Scaffold: EmployeeAppBar + state switch
│       └── widget/employee_list_page/   # widgets used only by that page:
│           ├── employee_app_bar.dart, sort_menu.dart, refresh_button.dart, refresh_employees.dart
│           ├── summary_header.dart, filter_bar.dart, results_bar.dart
│           ├── employee_surface.dart    # tappable rounded surface; tint, border and bar when highlighted
│           ├── employee_tile.dart       # phones and tablets
│           ├── employee_table_{columns,header,row}.dart   # wide screens
│           ├── employee_details.dart    # showEmployeeDetails(): bottom sheet or dialog
│           └── employee_avatar, highlight_badge, status_chip, employee_list_content, employee_list_skeleton
└── shared/
    ├── constant/constants.dart   # spacing (kHeight8…), radii, max width, durations
    ├── text_styles/              # AppText (regular, medium, semiBold, bold) + AppFontSize
    ├── theme/                    # AppColors, AppTheme (light/dark, Material 3), HighlightColors (the green)
    ├── utils/
    │   ├── exception/error_handler.dart        # ErrorKind + ErrorHandler.kindOf / getErrorMessage(error)
    │   ├── extension/                          # response_extensions (extractListData from the envelope), motion_extension
    │   └── responsive/content_layout.dart      # gutters + 1/2 tile columns for a width
    └── widgets/                  # animation/, loading/ (skeleton + shimmer), responsive/ (AdaptiveRow), ui_states/ (empty, error)
```

## Layer rules

- **Models** (`core/model/<domain>/`) use `CorextraJsonModel`: one typed getter per field (`String? get name => read('name');`); corextra converts the type and returns null for a missing or bad value instead of crashing. Never cast. A constructor that fills `json` exists only for building models in code (tests). Equality is corextra's default (the whole JSON), so a refresh with changed data always redraws.
- **Data source impl:** the endpoint path is a constant at the top; parse the response in the method with `response.extractListData()`, which reads `data` from the API's `{"status", "message", "data"}` envelope. It throws `FormatException` for any other shape, so a broken response shows an error, never a silently empty list. Error responses carry `message`, which `ErrorHandler` shows as is (except `429`, which gets a friendlier wait message).
- **Repo / data source methods** keep the zero_40 shape `try { ... } catch (e) { rethrow; }`: errors travel up to the cubit.
- **Cubits** catch errors and emit `Failure(error: e)`; the UI shows `ErrorStateWidget(error: ...)`, which picks the icon from `ErrorHandler.kindOf(error)` and the text from `ErrorHandler.getErrorMessage(error)` (spec §5 table). States are a `sealed` class with `CorextraDataClass` for value equality. One cubit per piece of state: the list request and the filter are separate cubits.
- **DI lifetimes:** data source and repo are `registerLazySingleton` against their abstract types; page cubits are `registerFactory` and provided by the page with `BlocProvider(create: ...)`, so their state goes when the page closes. `ThemeCubit` is the one app-wide cubit: `App` provides it above `MaterialApp`, so every route and dialog sees it.
- **`isHighlighted` comes from the API.** The app never recomputes the 5-year rule. Counting or filtering by it is fine.
- **Widgets** never call Dio or `sl`; only pages (and `App`, for `ThemeCubit`) read `sl` to create cubits.
- **Across features:** a feature may show another feature's presentation widget (the employee app bar shows `ThemeMenu`), never use its data layer.

## UI rules (user-friendly, responsive, attractive, animated)

- **Page shape:** the app bar (title, sort, refresh, theme) stays through every state; below it a shimmering skeleton of the real layout while loading (`SkeletonShimmer`, not a lone spinner), then the content, an empty view, or an error view with **Retry**. Switch between states with corextra's `FadeSlideTransition`.
- **Content:** stat cards, a search-and-filter toolbar pinned with `PinnedHeaderSliver`, a results line with the legend, then the employees. Tapping one opens `showEmployeeDetails()` from the loaded data (no extra request).
- **Refresh:** pull to refresh and the app bar button both call `refreshEmployees()`: the list stays on screen and a snackbar explains a failure.
- **Responsive:** a table from 1024 px, two tile columns from 768 px, one below (corextra breakpoints), content capped at 1200 and centred, app bar aligned to the same gutters. Use the width you get (`LayoutBuilder`), never device or platform checks. Lists are built lazily. Narrow stat cards switch to a compact form; chips scroll sideways edge to edge on phones.
- **Highlight:** green tint, green border, a green bar on the leading edge **and** a "5+ yrs" badge with an icon, so colour is never the only signal. The green comes from `HighlightColors` (a theme extension), so it is right in light and dark mode, with 4.5:1 text contrast.
- **Theme:** System by default (follows the device, live), Light or Dark from the app bar's `ThemeMenu`; the choice is saved and the app cross-fades (`themeAnimationStyle`, none when reducing motion).
- **Motion:** rows fade and rise in, staggered; counts count up; surfaces animate their colour; ink ripple and hover on every tappable row. Durations 150–350 ms from `constants.dart`. `context.motion(...)` returns zero when the OS asks to reduce motion.
- **Accessibility:** tap targets at least 48 dp, one `Semantics` label per employee from `semanticsLabel` ("Asha Rao. Engineering Manager · Engineering. Joined 9 Aug 2019. 7 years of service. Active. Long-service highlight."), a live region for the results count, text that wraps instead of clipping at large text sizes. Never put a `LayoutBuilder` inside `AdaptiveRow` (its `IntrinsicHeight` can't measure one): measure in the parent.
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

- `test/` mirrors `lib/`.
- **Model:** `EmployeeModel.fromJson` reads the spec §4 shape; bad values read as null/defaults. **Envelope:** `extractListData` reads `data`; any other shape throws.
- **Cubits** (`bloc_test`, fake `EmployeeRepo` / `FakeThemeRepo`): loading → success, loading → failure, refresh keeps the list on failure; filter, search and sort; theme starts from the saved choice, saves a new one, keeps it when saving fails.
- **Theme storage:** `ThemeRepoImpl` against shared_preferences' in-memory store: nothing saved or an unknown value → System, a saved choice survives the next launch.
- **Errors:** `ErrorHandler` gives each cause in spec §5 its kind and message, and never shows raw exception text.
- **Widgets:** the tile and the table row each show the badge and green border only when highlighted, and open the details on tap; the page covers loading, error → Retry, 429, filters, sort, details, Refresh, no matches (naming the search), empty → Refresh, and 200% text at phone, tablet and desktop widths.
- `flutter analyze` clean and `flutter test` green before a phase is ticked.

## Anti-patterns (rejected)

- Recomputing the 5-year rule in Dart.
- Dio or `sl` in widgets; a second `Dio()` instead of `api`.
- `String.fromEnvironment` outside `core/config/config.dart`.
- `as` casts or raw `json['x']` reads in models; models inside a feature folder.
- A second HTTP client, state-management library or DI container; code generation.
- Material `Icons.*`, inline colours, device or platform checks for layout, fixed widths that break on small screens.
- Animations that ignore "reduce motion" or delay the user's next action.
