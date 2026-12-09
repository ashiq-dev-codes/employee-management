import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Three counts at the top: total, active and long service. Counted from the API fields.
class SummaryHeader extends StatelessWidget {
  const SummaryHeader({super.key, required this.state});

  final EmployeeListSuccess state;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Expanded(
          child: _StatTile(
            icon: LucideIcons.users,
            value: state.employees.length,
            label: 'Total',
            color: colors.primary,
          ),
        ),
        Expanded(
          child: _StatTile(
            icon: LucideIcons.userCheck,
            value: state.activeCount,
            label: 'Active',
            color: colors.tertiary,
          ),
        ),
        Expanded(
          child: _StatTile(
            icon: LucideIcons.award,
            value: state.highlightedCount,
            label: 'Long service',
            color: HighlightColors.of(context).accent,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final int value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      container: true,
      label: '$label: $value',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(kRadiusLarge),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color),
              kHeight8,
              // Counts up from 0 on first show and to the new value after a refresh.
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: value),
                duration: context.motion(kDurationSlow * 2),
                curve: Curves.easeOutCubic,
                builder: (context, count, _) => Text(
                  '$count',
                  style: AppText.bold.textStyle(size: AppFontSize.s24),
                ),
              ),
              Text(
                label,
                style: AppText.regular.textStyle(
                  size: AppFontSize.s13,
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
