import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/highlight_badge.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:material_ui/material_ui.dart';

/// The page title and the legend that explains the green highlight.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Employees',
            style: AppText.bold.textStyle(size: AppFontSize.s28),
          ),
        ),
        kHeight8,
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const ExcludeSemantics(child: HighlightBadge()),
            Text(
              'Green = active with more than 5 years of service',
              style: AppText.regular.textStyle(
                size: AppFontSize.s14,
                color: muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
