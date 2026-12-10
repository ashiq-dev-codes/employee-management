import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_card.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/employee_list_tile.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The five latest joining dates (someone who starts next month included).
class RecentJoinersCard extends StatelessWidget {
  const RecentJoinersCard({super.key, required this.employees});

  static const _shown = 5;

  final List<EmployeeModel> employees;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final recent = employees.where((e) => e.joiningDate != null).toList()
      ..sort((a, b) => b.joiningDate!.compareTo(a.joiningDate!));

    return DashboardCard(
      icon: LucideIcons.sparkles,
      title: 'Recent joiners',
      child: Column(
        children: [
          for (final employee in recent.take(_shown))
            DashboardEmployeeTile(
              employee: employee,
              trailing: Text(
                employee.joinedLabel ?? '',
                style: AppText.regular.textStyle(
                  size: AppFontSize.s13,
                  color: muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
