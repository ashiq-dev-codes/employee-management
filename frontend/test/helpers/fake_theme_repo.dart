import 'package:employee_management/feature/theme/domain/repo/theme_repo.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the theme choice in memory and records every save.
class FakeThemeRepo implements ThemeRepo {
  FakeThemeRepo({this.savedMode = ThemeMode.system, this.failSave = false});

  @override
  ThemeMode savedMode;

  final bool failSave;
  final saved = <ThemeMode>[];

  @override
  Future<void> saveMode(ThemeMode mode) async {
    if (failSave) throw StateError('Storage unavailable');
    saved.add(mode);
    savedMode = mode;
  }
}
