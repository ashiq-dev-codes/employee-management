import 'package:material_ui/material_ui.dart';

/// The brand colour and the green used for long-service highlights.
abstract final class AppColors {
  static const Color brand = Color(0xFF3F51B5);

  // Long-service green, chosen so text on it keeps 4.5:1 contrast in both modes.
  static const Color greenLightTint = Color(0xFFE8F7EE);
  static const Color greenLightAccent = Color(0xFF15803D);
  static const Color greenDarkTint = Color(0xFF12291D);
  static const Color greenDarkAccent = Color(0xFF4ADE80);
  static const Color greenDarkOnAccent = Color(0xFF052E16);

  static final ColorScheme lightScheme = ColorScheme.fromSeed(seedColor: brand);
  static final ColorScheme darkScheme = ColorScheme.fromSeed(
    seedColor: brand,
    brightness: Brightness.dark,
  );
}
