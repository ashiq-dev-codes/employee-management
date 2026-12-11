import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_card.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One bar per department, biggest first (the server's order). The green part
/// of a bar is its long-service employees, counted by the API.
class DepartmentCard extends StatelessWidget {
  const DepartmentCard({super.key, required this.departments});

  final List<DepartmentCountModel> departments;

  @override
  Widget build(BuildContext context) {
    final most = departments.fold(
      1,
      (most, d) => d.total > most ? d.total : most,
    );

    return DashboardCard(
      icon: LucideIcons.building2,
      title: 'Departments',
      child: departments.isEmpty
          ? const _Empty()
          : Column(
              children: [
                for (final department in departments)
                  _DepartmentBar(
                    name: department.name ?? 'No department',
                    total: department.total,
                    highlighted: department.longService,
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
