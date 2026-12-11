import 'package:employee_management/app.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_surface.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Drives the real app the way a user does: finds things by what they say on
/// screen, and waits for the real API's answer instead of a fixed delay.
class AppRobot {
  AppRobot(this.tester);

  final WidgetTester tester;

  static const desktop = Size(1280, 900);
  static const phone = Size(390, 844);

  /// A cold start: only the saved token survives, as after quitting the app.
  /// [size] is the window the app sees (its MediaQuery), whatever the screen.
  Future<void> launch({Size size = desktop}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // What main() does on a real launch: a fresh AuthCubit, and the token
    // read back from the device.
    await sl.resetLazySingleton<AuthCubit>();
    AppConfig.token = await AppStorage.getToken;

    await tester.pumpWidget(App(key: UniqueKey()));
    await tester.pump();
  }

  Future<void> signIn({
    String email = 'admin@example.com',
    String password = 'password',
  }) async {
    await waitFor(_signInButton);
    await tester.enterText(field('Email'), email);
    await tester.enterText(field('Password'), password);
    await tester.tap(_signInButton);
  }

  Future<void> signOut() async {
    await tap(find.byTooltip('Account: Admin'));
    await tap(find.text('Sign out'));
    await expectLogin();
  }

  Future<void> expectLogin() => waitFor(_signInButton);

  /// The dashboard has loaded the team from the API.
  Future<void> expectDashboard() async {
    await waitFor(find.text('Total'));
    await tester.pumpAndSettle();
  }

  /// The sidebar or bottom bar entry comes before the page title in the tree.
  Future<void> openEmployees() async {
    await tap(find.text('Employees').first);
    await waitFor(_search);
  }

  /// Types into the search box, then waits for the server's results: the
  /// list asks only after a pause in typing (spec §5).
  Future<void> search(String text) async {
    await tester.enterText(_search, text);
    final list = tester.element(_search).read<EmployeeListCubit>();
    await waitUntil(
      () =>
          list.query.search == text.trim() && list.state is EmployeeListSuccess,
      'the results for "$text"',
    );
  }

  Future<void> fillForm({
    String? name,
    String? email,
    String? designation,
    String? department,
  }) async {
    await waitFor(field('Full name'));
    if (name != null) await tester.enterText(field('Full name'), name);
    if (email != null) await tester.enterText(field('Work email'), email);
    if (designation != null) {
      await tester.enterText(field('Designation'), designation);
    }
    if (department != null) {
      await tester.enterText(field('Department'), department);
    }
    await tester.pump();
  }

  /// Types the date into the Material date picker's text mode. On desktop the
  /// form is a dialog too, so look inside the picker only.
  Future<void> pickJoiningDate(DateTime date) async {
    await tap(field('Joining date'));
    await tap(find.byTooltip('Switch to input'));
    final typed =
        '${_two(date.month)}/${_two(date.day)}/${date.year.toString()}';
    await tester.enterText(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextField),
      ),
      typed,
    );
    await tap(find.text('OK'));
  }

  /// Saves the form and waits until the server has answered and it closed.
  Future<void> saveForm() async {
    await tap(find.text('Save'));
    await waitForAbsent(field('Full name'));
  }

  Future<void> openRowMenu(String name, String action) async {
    await tap(find.byTooltip('Actions for $name'));
    await tap(find.text(action));
  }

  /// Opens the details of [name] by tapping their row or tile.
  Future<void> openDetails(String name) async {
    await tap(rowOf(name));
    await waitFor(find.text('Employee ID'));
  }

  /// The row or tile of [name]: its highlight is what the server answered.
  EmployeeSurface row(String name) =>
      tester.widget<EmployeeSurface>(rowOf(name));

  // By the employee it shows, not by text: the search box can hold the same name.
  Finder rowOf(String name) => find.byWidgetPredicate(
    (w) => w is EmployeeSurface && w.semanticsLabel.startsWith('$name.'),
  );

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tap(Finder finder) async {
    await waitFor(finder);
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
  }

  /// Pumps frames until [finder] shows up: real requests take real time.
  Future<void> waitFor(
    Finder finder, {
    Duration timeout = const Duration(seconds: 20),
  }) => _pumpUntil(() => finder.evaluate().isNotEmpty, '$finder', timeout);

  Future<void> waitForAbsent(
    Finder finder, {
    Duration timeout = const Duration(seconds: 20),
  }) => _pumpUntil(() => finder.evaluate().isEmpty, 'no $finder', timeout);

  /// Waits until [check] holds, e.g. a row's highlight after a save.
  Future<void> waitUntil(
    bool Function() check,
    String description, {
    Duration timeout = const Duration(seconds: 20),
  }) => _pumpUntil(check, description, timeout);

  Future<void> _pumpUntil(
    bool Function() done,
    String description,
    Duration timeout,
  ) async {
    final deadline = DateTime.now().add(timeout);
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) {
        throw TestFailure('Timed out after $timeout waiting for $description');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  Finder get _signInButton => find.widgetWithText(FilledButton, 'Sign in');

  Finder get _search =>
      find.widgetWithText(TextField, 'Search name, email, role or department');

  static String _two(int value) => value.toString().padLeft(2, '0');
}
