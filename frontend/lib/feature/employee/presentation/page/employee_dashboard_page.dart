import 'package:corextra/corextra.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_content.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/dashboard_skeleton.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_button.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/widgets/app_bar/page_app_bar.dart';
import 'package:employee_management/shared/widgets/ui_states/error_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The team at a glance: counts, departments, long service and recent
/// joiners, all from the one summary request.
class EmployeeDashboardPage extends StatelessWidget {
  const EmployeeDashboardPage({
    super.key,
    required this.onViewAllLongService,
    this.greetingName,
    this.appActions = const [],
  });

  /// Opens Employees filtered to Long service.
  final VoidCallback onViewAllLongService;
  final String? greetingName;

  /// Extra app bar actions from the shell (Theme and account on phones).
  final List<Widget> appActions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(
        title: 'Dashboard',
        actions: [const RefreshButton(), ...appActions],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: BlocBuilder<EmployeeSummaryCubit, EmployeeSummaryState>(
          builder: (context, state) => FadeSlideTransition(
            duration: context.motion(kDurationMedium),
            child: switch (state) {
              EmployeeSummaryInitial() || EmployeeSummaryLoading() =>
                const DashboardSkeleton(key: ValueKey('loading')),
              EmployeeSummaryFailure(:final error) => ErrorStateWidget(
                key: const ValueKey('error'),
                title: "Couldn't load the dashboard",
                error: error,
                onRetry: context.read<EmployeeSummaryCubit>().getSummary,
              ),
              EmployeeSummaryLoaded(:final summary) => DashboardContent(
                key: const ValueKey('content'),
                summary: summary,
                greetingName: greetingName,
                onViewAllLongService: onViewAllLongService,
              ),
            },
          ),
        ),
      ),
    );
  }
}
