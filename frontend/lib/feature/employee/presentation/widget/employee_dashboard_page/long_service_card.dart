import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_card.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/employee_list_tile.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The highlighted employees (active, more than 5 years), longest service
/// first, with View all.
class LongServiceCard extends StatelessWidget {
  const LongServiceCard({
    super.key,
    required this.employees,
    required this.onViewAll,
  });

  static const _shown = 5;

  final List<EmployeeModel> employees;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final highlight = HighlightColors.of(context);
    final top = employees.where((e) => e.isHighlighted).toList()
      ..sort((a, b) => b.yearsOfService.compareTo(a.yearsOfService));

    return DashboardCard(
      icon: LucideIcons.award,
      title: 'Long service',
      action: top.isEmpty
          ? null
          : TextButton(onPressed: onViewAll, child: const Text('View all')),
      child: top.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No one has passed 5 years of service yet.',
                style: AppText.regular.textStyle(
                  size: AppFontSize.s14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          : Column(
              children: [
                for (final employee in top.take(_shown))
                  DashboardEmployeeTile(
                    employee: employee,
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: highlight.accent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        employee.serviceLabel,
                        style: AppText.semiBold.textStyle(
                          size: AppFontSize.s12,
                          color: highlight.onAccent,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
