import 'package:corextra/corextra.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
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
/// joiners, all from the one loaded list (no extra request).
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
        child: BlocBuilder<EmployeeListCubit, EmployeeListState>(
          builder: (context, state) => FadeSlideTransition(
            duration: context.motion(kDurationMedium),
            child: switch (state) {
              EmployeeListInitial() || EmployeeListLoading() =>
                const DashboardSkeleton(key: ValueKey('loading')),
              EmployeeListFailure(:final error) => ErrorStateWidget(
                key: const ValueKey('error'),
                title: "Couldn't load employees",
                error: error,
                onRetry: context.read<EmployeeListCubit>().getEmployees,
              ),
              EmployeeListSuccess() => DashboardContent(
                key: const ValueKey('content'),
                list: state,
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
