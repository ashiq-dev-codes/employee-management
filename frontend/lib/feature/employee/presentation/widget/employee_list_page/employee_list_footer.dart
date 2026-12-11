import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// The list's pull-up footer (as zero_40's `paginationFooter`): a spinner
/// while the next page loads, a tap-to-retry line if it failed, and "That's
/// everyone." after the last of several pages.
class EmployeeListFooter extends StatelessWidget {
  const EmployeeListFooter({
    super.key,
    required this.onRetry,
    required this.showEnd,
    required this.bottomSpace,
  });

  final VoidCallback onRetry;

  /// Room kept below the footer: the phone's Add button floats there.
  final double bottomSpace;

  /// Only worth saying when more than one page was loaded.
  final bool showEnd;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final style = AppText.regular.textStyle(
      size: AppFontSize.s14,
      color: muted,
    );

    return CustomFooter(
      height: 72 + bottomSpace,
      onClick: onRetry,
      builder: (context, mode) => Container(
        height: 72,
        alignment: Alignment.center,
        margin: EdgeInsets.only(bottom: bottomSpace),
        child: switch (mode) {
          LoadStatus.failed => Semantics(
            button: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Icon(LucideIcons.refreshCw, size: 16, color: muted),
                Flexible(
                  child: Text(
                    "Couldn't load more. Tap to try again.",
                    style: style,
                  ),
                ),
              ],
            ),
          ),
          LoadStatus.noMore when showEnd => Text(
            "That's everyone.",
            style: style,
          ),
          LoadStatus.loading || LoadStatus.canLoading => Semantics(
            label: 'Loading more employees',
            child: const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}
