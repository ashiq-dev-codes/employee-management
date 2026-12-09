import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The "5+ yrs" pill on long-service cards, so the highlight never relies on colour alone.
class HighlightBadge extends StatelessWidget {
  const HighlightBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final highlight = HighlightColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: highlight.accent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          Icon(LucideIcons.award, size: 14, color: highlight.onAccent),
          Text(
            '5+ yrs',
            style: AppText.bold.textStyle(
              size: AppFontSize.s12,
              color: highlight.onAccent,
            ),
          ),
        ],
      ),
    );
  }
}
