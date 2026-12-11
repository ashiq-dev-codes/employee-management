import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/app_robot.dart';

/// The whole app against the real API and a freshly seeded database (spec §7).
/// Run with `scripts/test.sh e2e`, which starts that API first.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await AppStorage.init();
    initDependencies();
  });

  // Every journey starts signed out, whatever the one before it left.
  setUp(() => AppStorage.removeToken);

  testWidgets('sign in: a wrong password is refused, the admin gets in', (
    tester,
  ) async {
    final app = AppRobot(tester);
    await app.launch();

    await app.signIn(password: 'not-the-password');
    await app.waitFor(find.text('These credentials do not match our records.'));

    await app.signIn();
    await app.expectDashboard();
    // The seeder's team (spec §2 cases).
    expect(find.text('20'), findsWidgets);
  });

  testWidgets('session: a restart signs straight in, until Sign out', (
    tester,
  ) async {
    final app = AppRobot(tester);
    await app.launch();
    await app.signIn();
    await app.expectDashboard();

    await app.launch();
    await app.expectDashboard();

    await app.signOut();
    await app.launch();
    await app.expectLogin();
  });

  testWidgets('employee lifecycle: add, refuse a duplicate, edit, delete', (
    tester,
  ) async {
    final app = AppRobot(tester);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final name = 'Lina Tester $stamp';

    await app.launch();
    await app.signIn();
    await app.expectDashboard();
    await app.openEmployees();

    // Add, joining today: new, so not highlighted.
    await app.tap(find.text('Add employee'));
    await app.fillForm(
      name: name,
      email: 'lina.$stamp@example.com',
      designation: 'QA Engineer',
      department: 'Engineering',
    );
    await app.saveForm();
    await app.search(name);
    expect(app.row(name).isHighlighted, isFalse);

    await app.openDetails(name);
    expect(find.textContaining('EMP-'), findsOneWidget);
    await app.tap(find.byTooltip('Close'));

    // A taken email: the server's 422 shows under the field.
    await app.tap(find.text('Add employee'));
    await app.fillForm(
      name: 'Someone Else',
      email: 'lina.$stamp@example.com',
      designation: 'QA Engineer',
      department: 'Engineering',
    );
    await app.tap(find.text('Save'));
    await app.waitFor(find.text('This email is already in use.'));
    await app.tap(find.byTooltip('Close'));
    await app.tap(find.text('Discard'));

    // Ten years ago: the server now highlights them.
    final now = DateTime.now();
    await app.openRowMenu(name, 'Edit');
    await app.pickJoiningDate(DateTime(now.year - 10, now.month, 1));
    await app.saveForm();
    await app.waitUntil(() => app.row(name).isHighlighted, 'the highlight');

    // Inactive: never highlighted, however long they served.
    await app.openRowMenu(name, 'Edit');
    await app.tap(find.byType(Switch));
    await app.saveForm();
    await app.waitUntil(() => !app.row(name).isHighlighted, 'no highlight');

    await app.openRowMenu(name, 'Delete');
    await app.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await app.waitForAbsent(app.rowOf(name));
  });

  testWidgets('phone: bottom bar, search, details sheet, full-screen form', (
    tester,
  ) async {
    final app = AppRobot(tester);
    await app.launch(size: AppRobot.phone);
    await app.signIn();
    await app.expectDashboard();
    expect(find.byType(NavigationBar), findsOneWidget);

    await app.openEmployees();
    await app.search('Asha');
    await app.openDetails('Asha Rao');
    expect(find.text('asha.rao@example.com'), findsOneWidget);
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tapAt(const Offset(195, 40));
    await tester.pumpAndSettle();

    await app.tap(find.text('Add'));
    await app.waitFor(find.text('Add employee'));
    expect(find.byType(Dialog), findsNothing);
    await app.tap(find.byTooltip('Close'));
    await app.waitFor(app.rowOf('Asha Rao'));
  });
}
