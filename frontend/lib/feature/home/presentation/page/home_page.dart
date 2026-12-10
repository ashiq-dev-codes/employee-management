import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth/auth_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_dashboard_page.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_list_page.dart';
import 'package:employee_management/feature/home/presentation/widget/account_menu.dart';
import 'package:employee_management/feature/home/presentation/widget/home_destination.dart';
import 'package:employee_management/feature/home/presentation/widget/home_rail.dart';
import 'package:employee_management/feature/theme/presentation/widget/theme_menu.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Signed in: the employee list loaded once and shared by Dashboard and
/// Employees.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<EmployeeListCubit>()..getEmployees()),
        BlocProvider(create: (_) => sl<EmployeeFilterCubit>()),
      ],
      child: const HomeShell(),
    );
  }
}

/// One shell, three sizes (spec §5): a bottom bar on phones, a rail on
/// tablets, a sidebar on desktops. Measured by the window width, never by device.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  /// Below this: phone layout with a bottom navigation bar.
  static const double railWidth = 600;

  /// From this: the rail grows into a sidebar with labels.
  static const double sidebarWidth = 1200;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  var _destination = HomeDestination.dashboard;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < HomeShell.railWidth;
    final user = context.select<AuthCubit, UserModel?>(
      (cubit) => switch (cubit.state) {
        AuthSignedIn(:final user) => user,
        _ => null,
      },
    );
    // On phones the page's own app bar carries Theme and the account.
    final appActions = compact
        ? const [ThemeMenu(), AccountMenu()]
        : const <Widget>[];

    final page = FadeSlideTransition(
      duration: context.motion(kDurationMedium),
      child: switch (_destination) {
        HomeDestination.dashboard => EmployeeDashboardPage(
          key: const ValueKey(HomeDestination.dashboard),
          greetingName: user?.displayName,
          appActions: appActions,
          onViewAllLongService: _openLongService,
        ),
        HomeDestination.employees => EmployeeListPage(
          key: const ValueKey(HomeDestination.employees),
          appActions: appActions,
        ),
      },
    );

    if (compact) {
      return Scaffold(
        body: page,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _destination.index,
          onDestinationSelected: (i) => _select(HomeDestination.values[i]),
          destinations: [
            for (final destination in HomeDestination.values)
              NavigationDestination(
                icon: Icon(destination.icon),
                label: destination.label,
              ),
          ],
        ),
      );
    }
    return Scaffold(
      body: Row(
        children: [
          HomeRail(
            extended: width >= HomeShell.sidebarWidth,
            selected: _destination,
            onSelected: _select,
          ),
          Expanded(child: page),
        ],
      ),
    );
  }

  void _select(HomeDestination destination) {
    if (destination != _destination) setState(() => _destination = destination);
  }

  void _openLongService() {
    context.read<EmployeeFilterCubit>().setFilter(EmployeeFilter.longService);
    _select(HomeDestination.employees);
  }
}
