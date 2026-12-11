import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/feature/home/presentation/page/home_page.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/employee_fixtures.dart';
import '../../../../helpers/fake_auth_repo.dart';
import '../../../../helpers/storage.dart';

void main() {
  late FakeAuthRepo authRepo;
  late AuthCubit auth;
  late EmployeeListCubit list;

  Future<void> pumpShell(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await launchStorage(token: 'abc');
    authRepo = FakeAuthRepo();
    auth = AuthCubit(repo: authRepo)..emit(AuthSuccess(user: admin));
    addTearDown(auth.close);
    final employees = FakeEmployeeRepo([sampleEmployees]);
    list = EmployeeListCubit(repo: employees)..getEmployees();
    addTearDown(list.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: auth),
          BlocProvider(create: (_) => ThemeCubit()),
          BlocProvider(
            create: (_) => EmployeeSummaryCubit(repo: employees)..getSummary(),
          ),
          BlocProvider.value(value: list),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          home: const HomeShell(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('phones get a bottom bar', (tester) async {
    await pumpShell(tester, const Size(390, 844));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('tablets get an icon rail', (tester) async {
    await pumpShell(tester, const Size(800, 1000));

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isFalse);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('desktops get a sidebar with labels and the account', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1400, 900));

    final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(rail.extended, isTrue);
    expect(find.text('admin@example.com'), findsOneWidget);
  });

  testWidgets('starts on the dashboard and switches to Employees', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1400, 900));
    expect(find.textContaining(', Admin'), findsOneWidget);

    await tester.tap(find.text('Employees').first);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Sort: Name A–Z'), findsOneWidget);
  });

  testWidgets('View all opens Employees filtered to long service', (
    tester,
  ) async {
    await pumpShell(tester, const Size(1400, 900));

    await tester.tap(find.text('View all'));
    await tester.pumpAndSettle();

    expect(list.query.filter, EmployeeFilter.longService);
    expect(find.byTooltip('Sort: Name A–Z'), findsOneWidget);
  });

  testWidgets(
    'the dashboard shows the summary: counts, departments, long service',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpShell(tester, const Size(1400, 1000));

      expect(find.bySemanticsLabel('Total: 3, employees'), findsOneWidget);
      expect(find.bySemanticsLabel('Active: 2, 67% of team'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Long service: 1, 50% of active'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Inactive: 1, 33% of team'), findsOneWidget);
      // The card reads its bars as one block, a line per department.
      expect(
        find.bySemanticsLabel(
          RegExp(
            'Engineering: 2 employees, 1 long service\nPeople: 1 employee, 0 long service',
          ),
        ),
        findsOneWidget,
      );
      // Asha leads Long service and is one of the recent joiners.
      expect(find.text('Asha Rao'), findsNWidgets(2));
      semantics.dispose();
    },
  );

  testWidgets('Sign out from the account menu', (tester) async {
    await pumpShell(tester, const Size(390, 844));

    await tester.tap(find.byTooltip('Account: Admin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(auth.state, const AuthLoggedOut());
    expect(authRepo.logoutCalls, 1);
  });

  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('tablet', const Size(800, 1000)),
    ('desktop', const Size(1400, 900)),
  ]) {
    testWidgets('200% text fits the dashboard on a $name', (tester) async {
      await pumpShell(tester, size, textScale: 2);

      // An overflow is reported as an exception, which would fail the test.
      expect(find.text('Dashboard'), findsWidgets);
    });
  }
}
