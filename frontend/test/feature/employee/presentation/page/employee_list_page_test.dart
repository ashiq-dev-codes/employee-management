import 'dart:async';

import 'package:dio/dio.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_form/employee_form_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_list_page.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_surface.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/employee_fixtures.dart';
import '../../../../helpers/http_errors.dart';
import '../../../../helpers/storage.dart';

/// A repo whose answer the test releases when it wants, to see the loading state.
class _PendingRepo extends FakeEmployeeRepo {
  _PendingRepo() : super(const []);

  final completer = Completer<EmployeePageModel>();

  @override
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  }) => completer.future;
}

/// 25 plain employees: page 1 holds the first 20, page 2 the last 5.
final _team = [
  for (var i = 1; i <= 25; i++)
    employee(id: i, name: 'Person $i', isHighlighted: false),
];
final _page1 = EmployeePageModel(
  employees: _team.sublist(0, 20),
  lastPage: 2,
  total: 25,
);
final _page2 = EmployeePageModel(
  employees: _team.sublist(20),
  currentPage: 2,
  lastPage: 2,
  total: 25,
);

/// The page's scrollable list (not the chips' sideways one).
final _list = find
    .descendant(
      of: find.byType(CustomScrollView),
      matching: find.byType(Scrollable),
    )
    .first;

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
            BlocProvider(
              create: (_) => EmployeeSummaryCubit(repo: repo)..getSummary(),
            ),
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

    repo.completer.complete(EmployeePageModel(employees: sampleEmployees));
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

  testWidgets('filter chips show the summary counts and ask the server', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final repo = FakeEmployeeRepo([
      sampleEmployees,
      [sampleEmployees[2]],
    ]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Long service, 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Inactive, 1'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Inactive'));
    await tester.pumpAndSettle();

    expect(repo.requests.last.param.filter, EmployeeFilter.inactive);
    expect(repo.requests.last.page, 1);
    expect(find.text('Meera Iyer'), findsOneWidget);
    expect(find.text('Asha Rao'), findsNothing);
    expect(
      find.textContaining('Showing 1 of 1', findRichText: true),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('search waits for a pause in typing, then asks the server', (
    tester,
  ) async {
    final repo = FakeEmployeeRepo([
      sampleEmployees,
      [sampleEmployees[0]],
    ]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'as');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(TextField), 'asha');
    await tester.pump(const Duration(milliseconds: 100));
    expect(repo.calls, 1);

    await tester.pumpAndSettle(EmployeeListCubit.searchDelay);
    expect(repo.calls, 2);
    expect(repo.requests.last.param.search, 'asha');
    expect(find.text('Rahul Menon'), findsNothing);
  });

  testWidgets('the sort menu asks the server for that order', (tester) async {
    final repo = FakeEmployeeRepo([
      sampleEmployees,
      [sampleEmployees[1], sampleEmployees[0], sampleEmployees[2]],
    ]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();

    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Asha Rao'), lessThan(top('Rahul Menon')));

    await tester.tap(find.byTooltip('Sort: Name A–Z'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Newest first'));
    await tester.pumpAndSettle();

    expect(repo.requests.last.param.sort, EmployeeSort.newest);
    expect(find.byTooltip('Sort: Newest first'), findsOneWidget);
    expect(top('Rahul Menon'), lessThan(top('Asha Rao')));
    expect(top('Asha Rao'), lessThan(top('Meera Iyer')));
  });

  testWidgets(
    "scrolling to the end loads the next page, then says that's everyone",
    (tester) async {
      final repo = FakeEmployeeRepo([_page1, _page2]);
      await pumpPage(tester, repo, size: const Size(1280, 900));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Showing 20 of 25', findRichText: true),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Person 25'),
        400,
        scrollable: _list,
      );
      await tester.pumpAndSettle();

      expect(repo.requests.last.page, 2);
      await tester.scrollUntilVisible(
        find.text("That's everyone."),
        200,
        scrollable: _list,
      );
      expect(repo.calls, 2);
    },
  );

  testWidgets('a page that fails to load offers a retry and keeps the list', (
    tester,
  ) async {
    // Page 2 fails (every time) until the test adds the good answer.
    final repo = FakeEmployeeRepo([_page1, offline]);
    await pumpPage(tester, repo, size: const Size(1280, 900));
    await tester.pumpAndSettle();

    final retry = find.text("Couldn't load more. Tap to try again.");
    await tester.scrollUntilVisible(
      find.text('Person 20'),
      400,
      scrollable: _list,
    );
    // One more pull past the end asks for page 2, which fails.
    await tester.drag(_list, const Offset(0, -300));
    await tester.pumpAndSettle();

    expect(repo.requests.last.page, 2);
    expect(retry, findsOneWidget);
    expect(find.text('Person 20'), findsOneWidget);

    repo.pages.add(_page2);
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(repo.requests.last.page, 2);
    expect(retry, findsNothing);
    expect(find.text('Person 21'), findsOneWidget);
  });

  testWidgets('pulling the list down refreshes it', (tester) async {
    final repo = FakeEmployeeRepo([
      sampleEmployees,
      [employee(id: 4, name: 'Nadia Khan')],
    ]);
    await pumpPage(tester, repo);
    await tester.pumpAndSettle();

    await tester.fling(_list, const Offset(0, 400), 1000);
    // The spinner stays for at least kMinBusy, even for a fast answer.
    await tester.pump(kMinBusy);
    await tester.pumpAndSettle();

    expect(repo.calls, 2);
    expect(repo.summaryCalls, 2);
    expect(find.text('Nadia Khan'), findsOneWidget);
    expect(find.text('Employee list updated.'), findsOneWidget);
    // Then the pull header holds its "done" look a moment before closing.
    await tester.pump(const Duration(seconds: 1));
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
      expect(repo.summaryCalls, 2);
      expect(find.text('Nadia Khan'), findsOneWidget);
      expect(find.text('Asha Rao'), findsNothing);
      expect(find.text('Employee list updated.'), findsOneWidget);
    },
  );

  testWidgets(
    'a search with no results offers Clear filters, which brings everyone back',
    (tester) async {
      final repo = FakeEmployeeRepo([
        sampleEmployees,
        <EmployeeModel>[],
        sampleEmployees,
      ]);
      await pumpPage(tester, repo);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle(EmployeeListCubit.searchDelay);
      expect(find.text('No matches'), findsOneWidget);
      expect(find.text('Nothing matches "zzz".'), findsOneWidget);

      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();

      expect(repo.requests.last.param, const EmployeeQueryParam());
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
      await tester.scrollUntilVisible(asha, 300, scrollable: _list);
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
