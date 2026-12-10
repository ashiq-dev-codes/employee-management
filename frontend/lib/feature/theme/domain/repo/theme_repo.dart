import 'package:material_ui/material_ui.dart';

/// Where the user's theme choice is kept between launches.
abstract class ThemeRepo {
  /// The saved choice, or [ThemeMode.system] when there is none.
  ThemeMode get savedMode;

  Future<void> saveMode(ThemeMode mode);
}
