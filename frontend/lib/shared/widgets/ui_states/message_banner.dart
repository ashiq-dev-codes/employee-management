import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// A one-line note above a form: an error (red) or information (neutral).
/// Read out by screen readers as soon as it appears.
class MessageBanner extends StatelessWidget {
  const MessageBanner.error(this.message, {super.key}) : isError = true;

  const MessageBanner.info(this.message, {super.key}) : isError = false;

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isError
        ? colors.errorContainer
        : colors.secondaryContainer;
    final foreground = isError
        ? colors.onErrorContainer
        : colors.onSecondaryContainer;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Icon(
                isError ? LucideIcons.circleAlert : LucideIcons.info,
                size: 20,
                color: foreground,
              ),
              Expanded(
                child: Text(
                  message,
                  style: AppText.medium.textStyle(
                    size: AppFontSize.s14,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
