import 'package:corextra/corextra.dart';
import 'package:employee_management/shared/utils/storage/local_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Everything the app keeps on the device: the sign-in token in the platform's
/// secure store (Keychain, Keystore), the theme choice in shared preferences.
abstract final class AppStorage {
  // The legacy macOS keychain needs no Keychain Sharing entitlement or
  // provisioning profile, so the app runs on any Mac.
  static const _secure = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  static late SharedPreferencesWithCache _preferences;

  /// Opens the preferences store. `main()` awaits it before the first frame,
  /// so the saved theme is ready and the app never flashes the wrong one.
  static Future<void> init() async {
    _preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {LocalStorage.themeMode},
      ),
    );
  }

  /*  Start - Auth Token Storage Management */

  static Future<void> setToken(String? value) async => isStringEmpty(value)
      ? await removeToken
      : await _secure.write(key: LocalStorage.token, value: value);

  /// The saved token, or null when there is none or the store can't be read
  /// (the admin then simply signs in again).
  static Future<String?> get getToken async {
    try {
      return await _secure.read(key: LocalStorage.token);
    } catch (e) {
      debugLog('Could not read the saved token: $e', level: LogLevel.warning);
      return null;
    }
  }

  static Future<void> get removeToken =>
      _secure.delete(key: LocalStorage.token);

  /*  End - Auth Token Storage Management */

  /*  Start - Theme Storage Management */

  /// Saved as the enum's name ("dark"). Anything else, such as a hand-edited
  /// value, reads as System instead of crashing.
  static ThemeMode get getThemeMode {
    final value = _preferences.get(LocalStorage.themeMode);
    final mode = value is String ? ThemeMode.values.asNameMap()[value] : null;
    return mode ?? ThemeMode.system;
  }

  static Future<void> setThemeMode(ThemeMode mode) =>
      _preferences.setString(LocalStorage.themeMode, mode.name);

  /*  End - Theme Storage Management */
}
