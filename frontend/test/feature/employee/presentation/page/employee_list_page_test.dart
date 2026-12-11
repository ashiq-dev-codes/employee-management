import 'dart:async';

import 'package:dio/dio.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_form/employee_form_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_list_page.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_surface.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/employee_fixtures.dart';
import '../../../../helpers/storage.dart';

/// A repo whose answer the test releases when it wants, to see the loading state.
class _PendingRepo extends FakeEmployeeRepo {
  _PendingRepo() : super(const []);

  final completer = Completer<List<EmployeeModel>>();

  @override
  Future<List<EmployeeModel>> getEmployees() => completer.future;
}

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    EmployeeRepo repo, {
    // Wide and tall by default: the table, with every sample row on screen.
    Size size = const Size(1280, 1600),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    sl.registerFactory(() => EmployeeFormCubit(repo: repo));
    addTearDown(sl.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => EmployeeListCubit(repo: repo)..getEmployees(),
            ),
            BlocProvider(create: (_) => EmployeeFilterCubit()),
            BlocProvider(create: (_) => ThemeCubit()),
          ],
          child: const EmployeeListPage(),
        ),
      ),
    );
  }

  setUp(launchStorage);

  testWidgets('shows the skeleton while loading, then the list', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final repo = _PendingRepo();
    await pumpPage(tester, repo);
    await tester.pump();

    expect(find.bySemanticsLabel('Loading employees'), findsOneWidget);

    repo.completer.complete(sampleEmployees);
    await tester.pumpAndSettle();

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Meera Iyer'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a failed load explains why, and Retry loads the list', (
    tester,
  ) async {
    final repo = FakeEmployeeRepo([
      DioException.connectionError(
        requestOptions: RequestOptions(path: 'employees'),
        reason: 'refused',
      ),
      sampleEmployees,
    ]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load employees"), findsOneWidget);
    expect(
      find.text('Could not connect to the server. Please check your network.'),
      findsOneWidget,
    );
    expect(find.byIcon(LucideIcons.wifiOff), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repo.calls, 2);
    expect(find.text("Couldn't load employees"), findsNothing);
    expect(find.text('Asha Rao'), findsOneWidget);
  });

  testWidgets('a rate-limited load asks the user to wait, with Retry', (
    tester,
  ) async {
    final request = RequestOptions(path: 'employees');
    final repo = FakeEmployeeRepo([
      DioException.badResponse(
        statusCode: 429,
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: 429,
          data: {
            'status': false,
            'message': 'Too Many Attempts.',
            'data': null,
          },
        ),
      ),
    ]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Too many requests in a short time. Wait a minute, then try again.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(LucideIcons.hourglass), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('filter chips narrow the list', (tester) async {
    await pumpPage(tester, FakeEmployeeRepo([sampleEmployees]));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pumpAndSettle();

    expect(find.text('Meera Iyer'), findsOneWidget);
    expect(find.text('Asha Rao'), findsNothing);
    expect(
      find.textContaining('Showing 1 of 3', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('the sort menu reorders the list', (tester) async {
    await pumpPage(tester, FakeEmployeeRepo([sampleEmployees]));
    await tester.pumpAndSettle();

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Asha Rao'), lessThan(top('Rahul Menon')));

    await tester.tap(find.byTooltip('Sort: Name A–Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Newest first'));
    await tester.pumpAndSettle();

    expect(top('Rahul Menon'), lessThan(top('Asha Rao')));
    expect(top('Asha Rao'), lessThan(top('Meera Iyer')));
  });

  testWidgets('tapping an employee opens their details', (tester) async {
    await pumpPage(tester, FakeEmployeeRepo([sampleEmployees]));
    await tester.pumpAndSettle();

    await tester.tap(
      find.ancestor(
        of: find.text('Asha Rao'),
        matching: find.byType(EmployeeSurface),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Employee ID'), findsOneWidget);
    expect(find.text('EMP-0001'), findsOneWidget);
    expect(
      find.textContaining('so this employee is highlighted'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets(
    'the Refresh button reloads the list, spins long enough to see, then says so',
    (tester) async {
      final repo = FakeEmployeeRepo([
        sampleEmployees,
        [employee(id: 4, name: 'Nadia Khan')],
      ]);
      await pumpPage(tester, repo);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Refresh'));
      // The fake answers at once, yet the spinner is still there at 0.5 s.
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.descendant(
          of: find.byTooltip('Refresh'),
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      await tester.pumpAndSettle();
      expect(repo.calls, 2);
      expect(find.text('Nadia Khan'), findsOneWidget);
      expect(find.text('Asha Rao'), findsNothing);
      expect(find.text('Employee list updated.'), findsOneWidget);
    },
  );

  testWidgets(
    'a search with no results offers Clear filters, which brings everyone back',
    (tester) async {
      await pumpPage(tester, FakeEmployeeRepo([sampleEmployees]));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No matches'), findsOneWidget);
      expect(find.text('Nothing matches "zzz".'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();

      expect(find.text('Asha Rao'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    },
  );

  for (final (name, size) in [
    ('phone', Size(360, 780)),
    ('tablet', Size(800, 1100)),
    ('desktop', Size(1280, 900)),
  ]) {
    testWidgets('200% text fits on a $name, list and details', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpPage(tester, FakeEmployeeRepo([sampleEmployees]), size: size);
      await tester.pumpAndSettle();
      final asha = find.ancestor(
        of: find.text('Asha Rao'),
        matching: find.byType(EmployeeSurface),
      );
      // The list is lazy: on a phone Asha's row is built only once scrolled to.
      await tester.scrollUntilVisible(
        asha,
        300,
        scrollable: find
            .descendant(
              of: find.byType(CustomScrollView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      // Centred, so the pinned toolbar can't cover it.
      await Scrollable.ensureVisible(tester.element(asha), alignment: 0.5);
      await tester.pumpAndSettle();
      await tester.tap(asha);
      await tester.pumpAndSettle();

      // An overflow is reported as an exception, which would fail the test.
      expect(find.text('Employee ID'), findsOneWidget);
    });
  }

  testWidgets('an empty company invites the first add; Refresh reloads', (
    tester,
  ) async {
    final repo = FakeEmployeeRepo([<EmployeeModel>[], sampleEmployees]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();

    expect(find.text('No employees yet'), findsOneWidget);
    expect(
      find.text('Add your first employee to get started.'),
      findsOneWidget,
    );
    // The header's Add button and the empty state's.
    expect(find.text('Add employee'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Refresh'));
    await tester.pumpAndSettle();

    expect(repo.calls, 2);
    expect(find.text('Asha Rao'), findsOneWidget);
  });
}
