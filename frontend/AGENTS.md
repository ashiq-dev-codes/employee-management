# Frontend — agent notes

The Flutter app for Employee Management (package `employee_management`, org `com.ashiq`). It runs on iOS, Android, web and macOS; the demo targets the iOS simulator, macOS and Chrome. Read [../AGENTS.md](../AGENTS.md) first (principles, clean DDD layers, git rules); this file adds frontend conventions.

## Stack

- **Flutter** (stable) and Dart 3. Lints from `flutter_lints`; `flutter analyze` must stay clean.
- **`flutter_bloc`**: Cubits only, no `Bloc` event classes.
- **`get_it`** for dependency injection.
- **`dio`** for HTTP, through one shared client in `lib/core/network/`.
- **`corextra`** (my own package): responsive breakpoints and context extensions, `FadeSlideTransition`, the Dio error handler, the network logger and the in-app DevTools overlay (debug builds only). Check it before writing a helper.
- **`lucide_icons_flutter`** for every icon.
- **`device_preview`** to check sizes, text scales and dark mode in debug (`DevicePreview(enabled: kDebugMode)`); does nothing in release.
- Dev: `flutter_test`, `bloc_test`.

## Dependency policy

- Add packages with `flutter pub add <name>`.
- **No code generation:** no `freezed`, `json_serializable` or `build_runner`. Hand-written `fromJson` and `==`/`hashCode` (or `Equatable` only if it pays off).
- **One of each:** Dio is the only HTTP client, flutter_bloc the only state management, get_it the only DI.
- **Animations with Flutter's own tools** (implicit animations, `AnimatedSwitcher`, `TweenAnimationBuilder`) and corextra's `FadeSlideTransition`. No animation package.
- **Navigation:** one screen, so no router package.

## Layout

```text
frontend/lib/
├── main.dart                    # initDependencies(), then runApp(AppRoot) inside DevicePreview
├── injection_container.dart     # `sl` (get_it) + initDependencies(): shared services, then initEmployeesInjection(sl)
├── root.dart                    # AppRoot: keyboard dismiss, app-wide providers (keep short)
├── app.dart                     # App: MaterialApp only (themes, DevTools overlay, home page)
├── core/
│   ├── config/config.dart       # AppConfig: API_BASE_URL, environment; the only String.fromEnvironment
│   └── network/api_client.dart  # Dio: base URL, timeouts, logger interceptor
├── shared/
│   ├── constant/constant.dart   # Spacing (kHeight8...), radii, durations, breakpoints
│   ├── text_styles/             # AppText + AppFontSize
│   ├── theme/
│   │   ├── app_colors.dart      # Brand colours, fixed light/dark schemes, the "long service" green
│   │   └── app_theme.dart       # AppTheme.light / .dark (Material 3)
│   ├── utils/exception/api_exception.dart  # One user-facing error type from any failed call
│   └── widgets/                 # Shared widgets (error view, empty view, skeleton)
└── features/employees/
    ├── employees_injection.dart                 # Registers repository + Cubit
    ├── domain/
    │   ├── entities/employee.dart               # Immutable entity: what the UI needs, no JSON
    │   └── repositories/employee_repository.dart  # abstract interface class EmployeeRepository
    ├── data/
    │   ├── models/employee_model.dart           # DTO: fromJson + toEntity()
    │   └── repositories/employee_repository_impl.dart  # Calls the API, maps DTO → entity, throws ApiException
    └── presentation/
        ├── cubit/employees_cubit.dart + employees_state.dart  # sealed states; filter + search live here
        ├── pages/employees_page.dart
        └── widgets/                              # employee_card, highlight_badge, summary_header, filter_bar, ...
```

## Layer rules

- **Domain** imports only `dart:core` (no Flutter, no Dio). `Employee` is immutable with value equality. `EmployeeRepository` is an `abstract interface class`, so tests pass a fake that `implements` it.
- **Data** is the only layer that knows JSON and Dio. `EmployeeModel.fromJson` validates the shape and `toEntity()` maps it; DTOs never reach the UI. Repository methods catch `DioException` and throw `ApiException`.
- **Presentation:** pages read the Cubit; the Cubit calls the repository interface. Widgets never call Dio or `sl` directly.
- **`isHighlighted` comes from the API.** The app never recomputes the 5-year rule. Counting or filtering by it is fine.
- **DI lifetimes:** Dio and repositories are `registerLazySingleton`; the screen Cubit is `registerFactory`, provided with `BlocProvider(create: (_) => sl<EmployeesCubit>()..load())` on the page.

## UI rules (user-friendly, responsive, attractive, animated)

- **States:** every load shows a skeleton (not a lone spinner), then the list, an empty view, or an error view with **Retry**. Pull to refresh on the list. Switch between states with `AnimatedSwitcher`.
- **Responsive layout** from corextra's breakpoints: one column on phones, two on tablets, three on wide screens, with content capped at a readable max width and centred. Use `LayoutBuilder` / constraints, never device or platform checks.
- **Highlight:** a highlighted card has the green tint, a green accent border **and** a "5+ yrs" badge with an icon, so colour is never the only signal. Same meaning in light and dark mode, with readable contrast (4.5:1 for text).
- **Motion:** cards enter with a short staggered `FadeSlideTransition`; filter changes animate; durations 150–350 ms from `constant.dart`. If `MediaQuery.disableAnimationsOf(context)` is true, skip motion.
- **Accessibility:** tap targets at least 48 dp, `Semantics` labels on badges and status chips ("Active, 7 years of service, long-service highlight"), text that survives 200% text scale without overflow (wrap, don't clip).
- **Look comes from `AppTheme`.** Features use `Theme.of(context).colorScheme.<role>` and `AppText`; no inline `TextStyle(...)` or hard-coded colours in features.
- **Icons:** `LucideIcons.*` only, never Material `Icons.*`.

## Configuration

- `AppConfig.apiBaseUrl` reads `--dart-define=API_BASE_URL=...`; default `http://127.0.0.1:8000/api`. Android emulator: `http://10.0.2.2:8000/api`.
- Local `http://` is allowed for development only: Android debug `usesCleartextTraffic`, iOS `NSAllowsLocalNetworking`, macOS `com.apple.security.network.client` entitlement.
- Chrome: the backend's CORS config must allow the web origin.

## Code style (frontend)

- **Small widgets.** Extract a widget class when a `build` gets long; classes, not helper methods that return widgets.
- **Cubit states are `sealed` classes** (`EmployeesLoading`, `EmployeesLoaded`, `EmployeesFailure`); handle them with exhaustive `switch`.
- **`const` constructors** wherever possible.
- **Package imports** (`package:employee_management/...`), not relative imports across features.
- Use `defaultTargetPlatform` / `kIsWeb`, never `dart:io`'s `Platform` (it throws on web).

## Tests

- `test/` mirrors `lib/`.
- **Model:** `EmployeeModel.fromJson` parses the spec §4 shape and maps to the entity.
- **Cubit** (`bloc_test`, fake repository): loading → loaded, loading → failure, filter and search.
- **Widgets:** a highlighted card shows the badge and green styling; a non-highlighted one doesn't; the error view's Retry calls `load()`.
- `flutter analyze` clean and `flutter test` green before a phase is ticked.

## Anti-patterns (rejected)

- Recomputing the 5-year rule in Dart.
- Dio, JSON or `sl` in widgets or the domain.
- `String.fromEnvironment` outside `core/config/config.dart`.
- A second HTTP client, state-management library or DI container; code generation for models.
- Material `Icons.*`, inline `TextStyle(...)`, hard-coded colours in features.
- Device or platform checks for layout; fixed pixel widths that break on small screens.
- Animations that ignore "reduce motion" or delay the user's next action.
