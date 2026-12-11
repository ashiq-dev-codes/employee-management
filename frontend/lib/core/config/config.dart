import 'package:flutter/foundation.dart';

/// The app's settings, in one place: build-time values (`--dart-define=KEY=value`)
/// and the sign-in token while the app runs.
abstract final class AppConfig {
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// The signed-in admin's token, in memory: read from `AppStorage` in
  /// `main()`, set by `AppInterceptor` at sign-in, cleared at sign-out.
  static String? token;

  /// Shows corextra's floating network and log inspector. Debug only.
  static const isDevToolsEnabled =
      kDebugMode && bool.fromEnvironment('DEVTOOLS');

  /// The Laravel API, ending in `/` so endpoint paths are added after `api/`.
  /// Without API_BASE_URL it points at `php artisan serve` on this machine.
  static String get apiBaseUrl {
    final url = _apiBaseUrl.isNotEmpty ? _apiBaseUrl : _localApiUrl;
    return url.endsWith('/') ? url : '$url/';
  }

  // The Android emulator reaches the host computer at 10.0.2.2; 127.0.0.1 is the emulator itself.
  static String get _localApiUrl =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:8000/api'
      : 'http://127.0.0.1:8000/api';
}
