import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// "Active" or "Inactive", with an icon as well as a colour.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = isActive
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;
    final foreground = isActive
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(
            isActive ? LucideIcons.userCheck : LucideIcons.userX,
            size: 14,
            color: foreground,
          ),
          // Wraps instead of overflowing in a narrow table column or at large text sizes.
          Flexible(
            child: Text(
              isActive ? 'Active' : 'Inactive',
              style: AppText.semiBold.textStyle(
                size: AppFontSize.s12,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
