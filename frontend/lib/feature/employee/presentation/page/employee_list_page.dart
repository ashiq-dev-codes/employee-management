import 'package:corextra/corextra.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_actions.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_content.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_skeleton.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_button.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/sort_menu.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/widgets/app_bar/page_app_bar.dart';
import 'package:employee_management/shared/widgets/ui_states/error_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Every employee, with the long-service ones highlighted in green, and the
/// way to add, edit and delete them. Uses the [EmployeeListCubit] and
/// filter cubit above it (the home page's, or a test's).
class EmployeeListPage extends StatelessWidget {
  const EmployeeListPage({super.key, this.appActions = const []});

  /// Extra app bar actions from the shell (Theme and account on phones).
  final List<Widget> appActions;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final loaded = context.select(
      (EmployeeListCubit cubit) => cubit.state is EmployeeListSuccess,
    );

    return Scaffold(
      appBar: PageAppBar(
        title: 'Employees',
        actions: [
          const SortMenu(),
          const RefreshButton(),
          if (!compact && loaded)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
              child: FilledButton.icon(
                onPressed: () => addEmployee(context),
                icon: const Icon(LucideIcons.userPlus, size: 18),
                label: const Text('Add employee'),
              ),
            ),
          ...appActions,
        ],
      ),
      floatingActionButton: compact && loaded
          ? FloatingActionButton.extended(
              onPressed: () => addEmployee(context),
              icon: const Icon(LucideIcons.userPlus),
              label: const Text('Add'),
            )
          : null,
      // The list pads the bottom inset; keep the sides (notches in landscape).
      body: SafeArea(
        top: false,
        bottom: false,
        child: BlocBuilder<EmployeeListCubit, EmployeeListState>(
          // Filter changes rebuild inside the content; only a new load state switches views.
          buildWhen: (previous, current) =>
              previous.runtimeType != current.runtimeType ||
              current is EmployeeListSuccess,
          builder: (context, state) => FadeSlideTransition(
            duration: context.motion(kDurationMedium),
            child: switch (state) {
              EmployeeListInitial() || EmployeeListLoading() =>
                const EmployeeListSkeleton(key: ValueKey('loading')),
              EmployeeListFailure(:final error) => ErrorStateWidget(
                key: const ValueKey('error'),
                title: "Couldn't load employees",
                error: error,
                onRetry: context.read<EmployeeListCubit>().getEmployees,
              ),
              EmployeeListSuccess() => EmployeeListContent(
                key: const ValueKey('content'),
                list: state,
              ),
            },
          ),
        ),
      ),
    );
  }
}
