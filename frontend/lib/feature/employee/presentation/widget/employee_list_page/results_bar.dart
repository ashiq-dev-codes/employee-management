import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/highlight_badge.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:material_ui/material_ui.dart';

/// "Showing 8 of 20" and the legend that explains the green highlight.
class ResultsBar extends StatelessWidget {
  const ResultsBar({super.key, required this.shown, required this.total});

  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 8,
      children: [
        Semantics(
          liveRegion: true,
          label: 'Showing $shown of $total employees',
          child: ExcludeSemantics(
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Showing '),
                  TextSpan(
                    text: '$shown',
                    style: AppText.bold.textStyle(size: AppFontSize.s14),
                  ),
                  TextSpan(text: ' of $total employees'),
                ],
              ),
              style: AppText.regular.textStyle(
                size: AppFontSize.s14,
                color: muted,
              ),
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const ExcludeSemantics(child: HighlightBadge()),
            Text(
              'Active, more than 5 years of service',
              style: AppText.regular.textStyle(
                size: AppFontSize.s13,
                color: muted,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
