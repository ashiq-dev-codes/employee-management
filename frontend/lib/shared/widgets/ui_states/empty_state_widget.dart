import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:material_ui/material_ui.dart';

/// A centred icon, title, subtitle and optional action for empty screens.
class EmptyStateWidget extends StatelessWidget {
  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  /// Uses the error colours (see ErrorStateWidget).
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: isError
                    ? colors.errorContainer
                    : colors.secondaryContainer,
                child: Icon(
                  icon,
                  size: 32,
                  color: isError
                      ? colors.onErrorContainer
                      : colors.onSecondaryContainer,
                ),
              ),
              kHeight16,
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppText.semiBold.textStyle(size: AppFontSize.s20),
              ),
              if (subtitle case final subtitle?) ...[
                kHeight8,
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: AppText.regular.textStyle(
                    size: AppFontSize.s14,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              if (action case final action?) ...[kHeight24, action],
            ],
          ),
        ),
      ),
    );
  }
}
