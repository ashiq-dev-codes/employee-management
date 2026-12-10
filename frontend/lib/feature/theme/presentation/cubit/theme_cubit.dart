import 'package:employee_management/feature/theme/domain/repo/theme_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The app's theme choice: System (follow the device), Light or Dark.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({required ThemeRepo repo}) : _repo = repo, super(repo.savedMode);

  final ThemeRepo _repo;

  /// Applies [mode] at once, then saves it for the next launch.
  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    try {
      await _repo.saveMode(mode);
    } catch (_) {
      // Not saved: the choice still applies until the app closes, which is
      // better than an error message about a preference.
    }
  }
}
