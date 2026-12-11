import 'package:corextra/corextra.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The app's theme choice: System (follow the device), Light or Dark. Starts
/// from the saved choice; `AppStorage.init()` must have run.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(AppStorage.getThemeMode);

  /// Applies [mode] at once, then saves it for the next launch.
  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    emit(mode);
    try {
      await AppStorage.setThemeMode(mode);
    } catch (e) {
      // Not saved: the choice still applies until the app closes, which is
      // better than an error message about a preference.
      debugLog('Could not save the theme: $e', level: LogLevel.warning);
    }
  }
}
