import 'package:flutter/foundation.dart';

/// Every setting the app reads at build time, in one place (`--dart-define=KEY=value`).
abstract final class AppConfig {
  static const _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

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
