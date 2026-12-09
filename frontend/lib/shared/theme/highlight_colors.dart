import 'package:employee_management/shared/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The long-service green as a theme extension, so widgets get the right
/// shade for light or dark mode from `Theme.of(context)`.
@immutable
final class HighlightColors extends ThemeExtension<HighlightColors> {
  const HighlightColors({
    required this.tint,
    required this.accent,
    required this.onAccent,
  });

  static const light = HighlightColors(
    tint: AppColors.greenLightTint,
    accent: AppColors.greenLightAccent,
    onAccent: Colors.white,
  );

  static const dark = HighlightColors(
    tint: AppColors.greenDarkTint,
    accent: AppColors.greenDarkAccent,
    onAccent: AppColors.greenDarkOnAccent,
  );

  /// Card background.
  final Color tint;

  /// Card border, badge background and icons.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  static HighlightColors of(BuildContext context) =>
      Theme.of(context).extension<HighlightColors>()!;

  @override
  HighlightColors copyWith({Color? tint, Color? accent, Color? onAccent}) {
    return HighlightColors(
      tint: tint ?? this.tint,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  HighlightColors lerp(HighlightColors? other, double t) {
    if (other == null) return this;
    return HighlightColors(
      tint: Color.lerp(tint, other.tint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
