import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_employees.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Reloads the list from the app bar, with a spinner while it runs
/// (pull to refresh isn't obvious with a mouse).
class RefreshButton extends StatefulWidget {
  const RefreshButton({super.key});

  @override
  State<RefreshButton> createState() => _RefreshButtonState();
}

class _RefreshButtonState extends State<RefreshButton> {
  bool _refreshing = false;

  @override
  Widget build(BuildContext context) {
    // The first load already shows the skeleton.
    final isLoading = context.select(
      (EmployeeListCubit cubit) =>
          cubit.state is EmployeeListInitial ||
          cubit.state is EmployeeListLoading,
    );

    return IconButton(
      tooltip: 'Refresh',
      onPressed: _refreshing || isLoading ? null : _refresh,
      icon: AnimatedSwitcher(
        duration: kDurationFast,
        child: _refreshing
            ? const SizedBox.square(
                key: ValueKey('busy'),
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(LucideIcons.refreshCw, key: ValueKey('idle')),
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await refreshEmployees(context);
    if (mounted) setState(() => _refreshing = false);
  }
}
