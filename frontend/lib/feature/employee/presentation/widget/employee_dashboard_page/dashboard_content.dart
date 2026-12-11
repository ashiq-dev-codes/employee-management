import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_greeting.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/department_card.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/long_service_card.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/recent_joiners_card.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_employees.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/summary_header.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/animation/staggered_entrance.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded dashboard: greeting, stat cards, then the cards in two columns
/// on wide screens or one on phones. Pull to refresh.
class DashboardContent extends StatelessWidget {
  const DashboardContent({
    super.key,
    required this.summary,
    required this.onViewAllLongService,
    this.greetingName,
  });

  /// From this content width the cards sit side by side.
  static const double _twoColumnWidth = 840;

  final EmployeeSummaryModel summary;
  final VoidCallback onViewAllLongService;
  final String? greetingName;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final (:gutter, columns: _) = contentLayout(constraints.maxWidth);
        final twoColumns = constraints.maxWidth - 2 * gutter >= _twoColumnWidth;
        final departments = DepartmentCard(departments: summary.departments);
        final longService = LongServiceCard(
          employees: summary.longServiceEmployees,
          onViewAll: onViewAllLongService,
        );
        final recent = RecentJoinersCard(employees: summary.recentJoiners);

        return RefreshIndicator(
          onRefresh: () => refreshEmployees(context),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 32 + bottomInset),
            children: [
              DashboardGreeting(name: greetingName),
              kHeight20,
              SummaryHeader(summary: summary, includeInactive: true),
              if (twoColumns)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: kGap,
                  children: [
                    Expanded(
                      child: StaggeredEntrance(index: 0, child: departments),
                    ),
                    Expanded(
                      child: Column(
                        spacing: kGap,
                        children: [
                          StaggeredEntrance(index: 1, child: longService),
                          StaggeredEntrance(index: 2, child: recent),
                        ],
                      ),
                    ),
                  ],
                )
              else
                for (final (index, card) in [
                  longService,
                  departments,
                  recent,
                ].indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: kGap),
                    child: StaggeredEntrance(index: index, child: card),
                  ),
            ],
          ),
        );
      },
    );
  }
}
