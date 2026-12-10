import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Stat cards: total, active and long service, plus inactive when
/// [includeInactive] (the dashboard). Counted from the API fields. Four cards
/// sit in one row when there is room, otherwise two rows of two.
class SummaryHeader extends StatelessWidget {
  const SummaryHeader({
    super.key,
    required this.state,
    this.includeInactive = false,
  });

  final EmployeeListSuccess state;
  final bool includeInactive;

  // Below this card width the icon box goes and the number shrinks.
  static const double _compactCardWidth = 180;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final total = state.employees.length;
    final active = state.activeCount;
    final inactive = total - active;
    final longService = state.highlightedCount;

    // Measured here: the equal-height row (IntrinsicHeight) can't hold a LayoutBuilder.
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = includeInactive ? 4 : 3;
        final perRow = count == 4 && _cardWidth(constraints, 4) < 150
            ? 2
            : count;
        final compact = _cardWidth(constraints, perRow) < _compactCardWidth;

        final cards = [
          _StatCard(
            icon: LucideIcons.users,
            label: 'Total',
            value: total,
            caption: includeInactive ? 'employees' : '$inactive inactive',
            color: colors.primary,
            compact: compact,
          ),
          _StatCard(
            icon: LucideIcons.userCheck,
            label: 'Active',
            value: active,
            caption: '${_percent(active, total)} of team',
            color: colors.tertiary,
            compact: compact,
          ),
          _StatCard(
            icon: LucideIcons.award,
            label: 'Long service',
            value: longService,
            caption: '${_percent(longService, active)} of active',
            color: HighlightColors.of(context).accent,
            compact: compact,
          ),
          if (includeInactive)
            _StatCard(
              icon: LucideIcons.userX,
              label: 'Inactive',
              value: inactive,
              caption: '${_percent(inactive, total)} of team',
              color: colors.outline,
              compact: compact,
            ),
        ];

        return Column(
          children: [
            for (var i = 0; i < cards.length; i += perRow)
              AdaptiveRow(
                columns: perRow,
                children: cards.sublist(i, i + perRow),
              ),
          ],
        );
      },
    );
  }

  static double _cardWidth(BoxConstraints constraints, int perRow) =>
      (constraints.maxWidth - (perRow - 1) * kGap) / perRow;

  static String _percent(int part, int whole) =>
      whole == 0 ? '0%' : '${(part * 100 / whole).round()}%';
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.color,
    required this.compact,
  });

  final IconData icon;
  final String label;
  final int value;
  final String caption;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: '$label: $value, $caption',
      child: ExcludeSemantics(
        child: Container(
          padding: EdgeInsets.all(compact ? 12 : kGap),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(kRadiusLarge),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact)
                Icon(icon, size: 18, color: color)
              else
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: color),
                ),
              compact ? kHeight8 : kHeight12,
              // Counts up from 0 on first show and to the new value after a refresh.
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: value),
                duration: context.motion(kDurationSlow * 2),
                curve: Curves.easeOutCubic,
                builder: (context, count, _) => Text(
                  '$count',
                  style: AppText.bold.textStyle(
                    size: compact ? AppFontSize.s24 : AppFontSize.s28,
                  ),
                ),
              ),
              Text(
                label,
                style: AppText.semiBold.textStyle(
                  size: compact ? AppFontSize.s13 : AppFontSize.s14,
                ),
              ),
              kHeight4,
              Text(
                caption,
                style: AppText.regular.textStyle(
                  size: AppFontSize.s12,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
