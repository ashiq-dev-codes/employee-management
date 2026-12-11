import 'package:employee_management/feature/employee/presentation/cubit/employee_form/employee_form_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_list_page.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/employee_fixtures.dart';
import '../../../../helpers/http_errors.dart';

void main() {
  late FakeEmployeeRepo repo;

  Future<void> pumpPage(
    WidgetTester tester, {
    Size size = const Size(1280, 1000),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    sl.registerFactory(() => EmployeeFormCubit(repo: repo));
    addTearDown(sl.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => EmployeeListCubit(repo: repo)..getEmployees(),
            ),
            BlocProvider(
              create: (_) => EmployeeSummaryCubit(repo: repo)..getSummary(),
            ),
          ],
          child: const EmployeeListPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> fillNewEmployee(WidgetTester tester) async {
    await tester.enterText(field('Full name'), '  Lina Haddad ');
    await tester.enterText(field('Work email'), 'Lina@Example.com');
    await tester.enterText(field('Designation'), 'Product Designer');
    await tester.enterText(field('Department'), 'Design');
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
  }

  // Clicks the ⋮ icon itself and checks the menu opened, not the details
  // (which also have Edit and Delete).
  Future<void> openRowMenu(
    WidgetTester tester,
    String name,
    String action,
  ) async {
    await tester.tap(
      find.descendant(
        of: find.byTooltip('Actions for $name'),
        matching: find.byIcon(LucideIcons.ellipsisVertical),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Employee ID'), findsNothing);
    await tester.tap(find.text(action));
    await tester.pumpAndSettle();
  }

  // A tap that lands on another widget than the one aimed at fails the test.
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() => repo = FakeEmployeeRepo([sampleEmployees]));

  testWidgets('add: checks the fields, saves, then reloads page 1', (
    tester,
  ) async {
    // After the add, the server's page 1 includes Lina.
    final lina = employee(id: 101, name: 'Lina Haddad', isHighlighted: false);
    repo = FakeEmployeeRepo([
      sampleEmployees,
      [...sampleEmployees, lina],
    ]);
    await pumpPage(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add employee'));
    await tester.pumpAndSettle();

    await save(tester);
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(repo.added, isEmpty);

    await fillNewEmployee(tester);
    await save(tester);

    expect(repo.added.single.toJson(), containsPair('name', 'Lina Haddad'));
    expect(
      repo.added.single.toJson(),
      containsPair('email', 'lina@example.com'),
    );
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Lina Haddad added'), findsOneWidget);
    expect(repo.requests.last.page, 1);
    expect(repo.summaryCalls, 2);
    expect(find.text('Lina Haddad'), findsOneWidget);
  });

  testWidgets("add: the server's 422 shows under its field", (tester) async {
    repo.writeError = httpError(
      422,
      errors: {
        'email': ['This email is already in use.'],
      },
    );
    await pumpPage(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add employee'));
    await tester.pumpAndSettle();

    await fillNewEmployee(tester);
    await save(tester);

    expect(find.text('This email is already in use.'), findsOneWidget);
    expect(find.byType(Dialog), findsOneWidget);
  });

  testWidgets('add: closing with changes asks first', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Add employee'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Full name'), 'Lina');
    // Let the form rebuild, so it knows it has changes.
    await tester.pump();

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('Add employee'), findsWidgets);
    expect(find.text('Lina'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Discard'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('edit: starts from the employee and saves the change', (
    tester,
  ) async {
    await pumpPage(tester);
    await openRowMenu(tester, 'Asha Rao', 'Edit');

    expect(find.text('Employee ID EMP-0001'), findsOneWidget);
    expect(find.text('Asha Rao'), findsWidgets);
    await tester.enterText(field('Designation'), 'Head of Engineering');
    await save(tester);

    expect(repo.updated.single.$1, 1);
    expect(find.text('Changes saved'), findsOneWidget);
    expect(find.text('Head of Engineering'), findsOneWidget);
    // In place: no list reload, only the summary.
    expect(repo.calls, 1);
    expect(repo.summaryCalls, 2);
  });

  testWidgets('delete: asks first, then removes the row', (tester) async {
    await pumpPage(tester);
    await openRowMenu(tester, 'Asha Rao', 'Delete');

    expect(find.text('Delete Asha Rao?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(repo.deleted, [1]);
    expect(find.text('Asha Rao deleted'), findsOneWidget);
    expect(find.text('Asha Rao'), findsNothing);
    expect(
      find.textContaining('Showing 2 of 2', findRichText: true),
      findsOneWidget,
    );
    expect(repo.summaryCalls, 2);
  });

  testWidgets('delete: a failure keeps the row and says why', (tester) async {
    repo.writeError = offline;
    await pumpPage(tester);
    await openRowMenu(tester, 'Asha Rao', 'Delete');

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Could not connect to the server'),
      findsOneWidget,
    );
    expect(find.text('Asha Rao'), findsOneWidget);
  });

  testWidgets('phone: Add opens a full-screen form', (tester) async {
    await pumpPage(tester, size: const Size(390, 844));

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.widgetWithText(AppBar, 'Add employee'), findsOneWidget);
  });

  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('desktop', const Size(1280, 1000)),
  ]) {
    testWidgets('200% text fits the form on a $name', (tester) async {
      await pumpPage(tester, size: size, textScale: 2);
      final add = size.width < 600
          ? find.widgetWithText(FloatingActionButton, 'Add')
          : find.widgetWithText(FilledButton, 'Add employee');

      await tester.tap(add);
      await tester.pumpAndSettle();
      await save(tester);

      // An overflow is reported as an exception, which would fail the test.
      expect(find.text('Enter a name.'), findsOneWidget);
    });
  }
}
