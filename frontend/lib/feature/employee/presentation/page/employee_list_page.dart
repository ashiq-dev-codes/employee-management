import 'package:corextra/corextra.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_app_bar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_content.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_skeleton.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/widgets/ui_states/error_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Every employee, with the long-service ones highlighted in green.
class EmployeeListPage extends StatelessWidget {
  const EmployeeListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<EmployeeListCubit>()..getEmployees()),
        BlocProvider(create: (_) => sl<EmployeeFilterCubit>()),
      ],
      child: const EmployeeListView(),
    );
  }
}

/// The page body for whatever cubits are above it (tests provide their own).
class EmployeeListView extends StatelessWidget {
  const EmployeeListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const EmployeeAppBar(),
      // The app bar covers the top inset and the list pads the bottom one; keep the sides (notches in landscape).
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
                subtitle: ErrorHandler.getErrorMessage(error),
                onTryAgainPressed: context
                    .read<EmployeeListCubit>()
                    .getEmployees,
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
