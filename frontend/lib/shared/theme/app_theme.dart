import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/theme/app_colors.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The app's look in one place, for light and dark mode (Material 3).
/// Screens use these defaults instead of styling widgets one by one.
abstract final class AppTheme {
  static ThemeData get light =>
      _build(AppColors.lightScheme, HighlightColors.light);
  static ThemeData get dark =>
      _build(AppColors.darkScheme, HighlightColors.dark);

  static ThemeData _build(ColorScheme colors, HighlightColors highlight) {
    final rounded = BorderRadius.circular(kRadius);

    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      extensions: [highlight],
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kRadiusLarge),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerHighest.withValues(alpha: 0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: rounded,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: rounded,
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: rounded),
        showCheckmark: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: RoundedRectangleBorder(borderRadius: rounded),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: rounded),
      ),
    );
  }
}
