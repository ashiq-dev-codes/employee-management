import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_card.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One bar per department, biggest first. The green part of a bar is its
/// long-service employees (from the API's `is_highlighted`).
class DepartmentCard extends StatelessWidget {
  const DepartmentCard({super.key, required this.employees});

  final List<EmployeeModel> employees;

  @override
  Widget build(BuildContext context) {
    final groups = <String, ({int total, int highlighted})>{};
    for (final e in employees) {
      final name = (e.department?.trim().isNotEmpty ?? false)
          ? e.department!.trim()
          : 'No department';
      final g = groups[name] ?? (total: 0, highlighted: 0);
      groups[name] = (
        total: g.total + 1,
        highlighted: g.highlighted + (e.isHighlighted ? 1 : 0),
      );
    }
    final rows = groups.entries.toList()
      ..sort((a, b) => b.value.total.compareTo(a.value.total));
    final most = rows.isEmpty ? 1 : rows.first.value.total;

    return DashboardCard(
      icon: LucideIcons.building2,
      title: 'Departments',
      child: rows.isEmpty
          ? const _Empty()
          : Column(
              children: [
                for (final MapEntry(key: name, :value) in rows)
                  _DepartmentBar(
                    name: name,
                    total: value.total,
                    highlighted: value.highlighted,
                    most: most,
                  ),
              ],
            ),
    );
  }
}

class _DepartmentBar extends StatelessWidget {
  const _DepartmentBar({
    required this.name,
    required this.total,
    required this.highlighted,
    required this.most,
  });

  final String name;
  final int total;
  final int highlighted;
  final int most;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final green = HighlightColors.of(context).accent;

    return Semantics(
      label:
          '$name: $total ${total == 1 ? 'employee' : 'employees'}, '
          '$highlighted long service',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: AppText.medium.textStyle(size: AppFontSize.s14),
                    ),
                  ),
                  Text(
                    '$total',
                    style: AppText.semiBold.textStyle(size: AppFontSize.s14),
                  ),
                ],
              ),
              // Grows from empty on first show.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: context.motion(kDurationSlow * 2),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    height: 8,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ColoredBox(
                            color: colors.surfaceContainerHighest,
                          ),
                        ),
                        FractionallySizedBox(
                          // Full height: a bare ColoredBox would be 0 tall.
                          heightFactor: 1,
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: t * total / most,
                          child: ColoredBox(color: colors.primary),
                        ),
                        FractionallySizedBox(
                          heightFactor: 1,
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: t * highlighted / most,
                          child: ColoredBox(color: green),
                        ),
                      ],
                    ),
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

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      'No employees yet.',
      style: AppText.regular.textStyle(
        size: AppFontSize.s14,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
