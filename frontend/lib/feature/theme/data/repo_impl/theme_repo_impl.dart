import 'package:employee_management/feature/theme/domain/repo/theme_repo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the theme choice in the device's settings store (shared_preferences).
class ThemeRepoImpl implements ThemeRepo {
  ThemeRepoImpl(this._prefs);

  /// The one key this feature stores, and the store's allow-list.
  static const key = 'theme_mode';

  final SharedPreferencesWithCache _prefs;

  // Saved as the enum's name ("dark"). Anything else, such as a hand-edited
  // value, reads as System instead of crashing.
  @override
  ThemeMode get savedMode {
    final value = _prefs.get(key);
    final mode = value is String ? ThemeMode.values.asNameMap()[value] : null;
    return mode ?? ThemeMode.system;
  }

  @override
  Future<void> saveMode(ThemeMode mode) => _prefs.setString(key, mode.name);
}
