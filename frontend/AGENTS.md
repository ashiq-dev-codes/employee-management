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
- Dev: `flutter_test`, `bloc_test`.
- Not used: `device_preview` (3.0.0 doesn't compile for web on this Flutter version, and Chrome is a demo target), `equatable` (corextra's `CorextraDataClass` does the same job), code generation.

## Layout

```text
frontend/lib/
├── main.dart                     # initDependencies(), then runApp(App)
├── app.dart                      # MaterialApp: themes, keyboard dismiss, DevTools overlay, home page
├── injection_container.dart      # `sl` (get_it) + initDependencies(): calls each feature's init<Name>Injection(sl)
├── core/
│   ├── config/
│   │   ├── config.dart           # AppConfig: API_BASE_URL, DEVTOOLS; the only String.fromEnvironment
│   │   └── dio.dart              # `api`: the one Dio client (base URL, timeouts, Accept: JSON, logger)
│   ├── model/employee/employee_model.dart   # EmployeeModel with CorextraJsonModel
│   └── enum/employee/employee_filter.dart   # All · Long service · Active · Inactive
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
│       ├── cubit/employee_filter/  # EmployeeFilterCubit + state (chip + search text)
│       ├── page/employee_list_page.dart
│       └── widget/employee_list_page/   # widgets used only by that page (card, header, filters, skeleton…)
└── shared/
    ├── constant/constants.dart   # spacing (kHeight8…), radii, max width, durations
    ├── text_styles/              # AppText (regular, medium, semiBold, bold) + AppFontSize
    ├── theme/                    # AppColors, AppTheme (light/dark, Material 3), HighlightColors (the green)
    ├── utils/
    │   ├── exception/error_handler.dart        # ErrorHandler.getErrorMessage(error)
    │   ├── extension/                          # response_extensions (extractListData), motion_extension
    │   └── responsive/content_layout.dart      # gutters + 1/2/3 columns for a width
    └── widgets/                  # animation/, loading/ (skeleton), responsive/ (AdaptiveRow), ui_states/ (empty, error)
```

## Layer rules

- **Models** (`core/model/<domain>/`) use `CorextraJsonModel`: one typed getter per field (`String? get name => read('name');`); corextra converts the type and returns null for a missing or bad value instead of crashing. Never cast. A constructor that fills `json` exists only for building models in code (tests). Equality is corextra's default (the whole JSON), so a refresh with changed data always redraws.
- **Data source impl:** the endpoint path is a constant at the top; parse the response in the method with `response.extractListData()`. It throws `FormatException` for a wrong shape, so a broken response shows an error, never a silently empty list.
- **Repo / data source methods** keep the zero_40 shape `try { ... } catch (e) { rethrow; }`: errors travel up to the cubit.
- **Cubits** catch errors and emit `Failure(error: e)`; the UI shows `ErrorHandler.getErrorMessage(error)`. States are a `sealed` class with `CorextraDataClass` for value equality. One cubit per piece of state: the list request and the filter are separate cubits.
- **DI lifetimes:** data source and repo are `registerLazySingleton` against their abstract types; page cubits are `registerFactory` and provided by the page with `BlocProvider(create: ...)`, so their state goes when the page closes.
- **`isHighlighted` comes from the API.** The app never recomputes the 5-year rule. Counting or filtering by it is fine.
- **Widgets** never call Dio or `sl`; only the page reads `sl` to create its cubits.

## UI rules (user-friendly, responsive, attractive, animated)

- **States:** a skeleton of the real layout while loading (not a lone spinner), then the list, an empty view, or an error view with **Retry**. Pull to refresh keeps the current list on screen and shows a snackbar if it fails. Switch between states with corextra's `FadeSlideTransition`.
- **Responsive:** one column on phones, two on tablets, three on wide screens (corextra breakpoints 768 / 1024), content capped at 1200 and centred. Use the width you get (`LayoutBuilder`), never device or platform checks. The grid is built lazily, a row at a time.
- **Highlight:** green tint, green border **and** a "5+ yrs" badge with an icon, so colour is never the only signal. The green comes from `HighlightColors` (a theme extension), so it is right in light and dark mode, with 4.5:1 text contrast.
- **Motion:** cards fade and rise in, staggered; counts count up; cards animate their colour. Durations 150–350 ms from `constants.dart`. `context.motion(...)` returns zero when the OS asks to reduce motion.
- **Accessibility:** tap targets at least 48 dp, one `Semantics` label per card ("Asha Rao. Engineering Manager, Engineering. Joined 9 Aug 2019. 7 years of service. Active. Long-service highlight."), text that wraps instead of clipping at large text sizes.
- **Look:** colours from `Theme.of(context).colorScheme` or `HighlightColors`, text from `AppText` (leave the colour out to inherit the theme's), icons from `LucideIcons`. No hard-coded colours or Material `Icons.*` in features.

## Configuration

- `AppConfig.apiBaseUrl` reads `--dart-define=API_BASE_URL=...`. Default: `http://127.0.0.1:8000/api`, or `http://10.0.2.2:8000/api` on Android (the emulator's address for the host computer). A trailing `/` is added so paths like `employees` land after `api/`.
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
- **Model:** `EmployeeModel.fromJson` reads the spec §4 shape; bad values read as null/defaults.
- **Cubits** (`bloc_test`, fake `EmployeeRepo`): loading → success, loading → failure, refresh keeps the list on failure; filter and search.
- **Widgets:** a highlighted card shows the badge and green border; a normal one doesn't; the error view's Retry reloads.
- `flutter analyze` clean and `flutter test` green before a phase is ticked.

## Anti-patterns (rejected)

- Recomputing the 5-year rule in Dart.
- Dio or `sl` in widgets; a second `Dio()` instead of `api`.
- `String.fromEnvironment` outside `core/config/config.dart`.
- `as` casts or raw `json['x']` reads in models; models inside a feature folder.
- A second HTTP client, state-management library or DI container; code generation.
- Material `Icons.*`, inline colours, device or platform checks for layout, fixed widths that break on small screens.
- Animations that ignore "reduce motion" or delay the user's next action.
