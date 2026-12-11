import 'package:employee_management/feature/employee/presentation/widget/employee_actions.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_content.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_button.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/sort_menu.dart';
import 'package:employee_management/shared/widgets/app_bar/page_app_bar.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The employees, a page at a time, with the long-service ones highlighted in
/// green, and the way to add, edit and delete them. Uses the list and summary
/// cubits above it (the home page's, or a test's).
class EmployeeListPage extends StatelessWidget {
  const EmployeeListPage({super.key, this.appActions = const []});

  /// Extra app bar actions from the shell (Theme and account on phones).
  final List<Widget> appActions;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;

    return Scaffold(
      appBar: PageAppBar(
        title: 'Employees',
        actions: [
          const SortMenu(),
          const RefreshButton(),
          if (!compact)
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
      floatingActionButton: compact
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
        child: const EmployeeListContent(),
      ),
    );
  }
}
