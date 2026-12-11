import 'dart:async';

import 'package:employee_management/feature/auth/presentation/cubit/auth/auth_cubit.dart';
import 'package:employee_management/feature/auth/presentation/cubit/login/login_cubit.dart';
import 'package:employee_management/feature/auth/presentation/page/login_page.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_auth_repo.dart';
import '../../../../helpers/fake_theme_repo.dart';
import '../../../../helpers/http_errors.dart';

void main() {
  late FakeAuthRepo repo;
  late AuthCubit auth;

  Future<void> pumpLogin(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    String? notice,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    sl.registerFactory(() => LoginCubit(repo: repo));
    addTearDown(sl.reset);
    auth = AuthCubit(repo: repo);
    addTearDown(auth.close);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: auth),
          BlocProvider(create: (_) => ThemeCubit(repo: FakeThemeRepo())),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          home: LoginPage(notice: notice),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // [settle] is off when the sign-in succeeds: the button keeps spinning
  // until the app swaps the page, which this test doesn't mount.
  Future<void> signIn(
    WidgetTester tester,
    String email,
    String password, {
    bool settle = true,
  }) async {
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), email);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      password,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    settle ? await tester.pumpAndSettle() : await tester.pump();
  }

  setUp(() => repo = FakeAuthRepo());

  testWidgets('checks the fields before calling the server', (tester) async {
    await pumpLogin(tester);

    await signIn(tester, '', '');

    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(auth.state, isNot(isA<AuthSignedIn>()));
  });

  // Tests run as a debug build, like `flutter run`.
  testWidgets('debug builds start with the demo admin filled in', (
    tester,
  ) async {
    await pumpLogin(tester);

    expect(find.text('admin@example.com'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pump();

    expect(auth.state, AuthSignedIn(user: admin));
  });

  testWidgets('signs in and hands the user to the app', (tester) async {
    await pumpLogin(tester);

    await signIn(tester, 'admin@example.com', 'password', settle: false);

    expect(auth.state, AuthSignedIn(user: admin));
  });

  testWidgets('shows a spinner and locks the form while signing in', (
    tester,
  ) async {
    repo.holdSignIn = Completer<void>();
    await pumpLogin(tester);

    await signIn(tester, 'admin@example.com', 'password', settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    repo.holdSignIn!.complete();
    await tester.pump();
  });

  testWidgets('wrong credentials show under the email', (tester) async {
    repo.signInError = httpError(
      422,
      errors: {
        'email': ['These credentials do not match our records.'],
      },
    );
    await pumpLogin(tester);

    await signIn(tester, 'admin@example.com', 'nope');

    expect(
      find.text('These credentials do not match our records.'),
      findsOneWidget,
    );
  });

  testWidgets('a non-admin gets a banner with the server message', (
    tester,
  ) async {
    repo.signInError = httpError(403, message: 'Only admins can use this app.');
    await pumpLogin(tester);

    await signIn(tester, 'asha@example.com', 'secret');

    expect(find.text('Only admins can use this app.'), findsOneWidget);
  });

  testWidgets('says why the user is here after an expired session', (
    tester,
  ) async {
    await pumpLogin(tester, notice: AuthCubit.sessionExpiredMessage);

    expect(find.text(AuthCubit.sessionExpiredMessage), findsOneWidget);
  });

  testWidgets('wide screens add the brand panel', (tester) async {
    await pumpLogin(tester, size: const Size(1280, 800));

    expect(find.text('Manage your team'), findsOneWidget);
  });

  for (final (name, size) in [
    ('phone', const Size(390, 844)),
    ('desktop', const Size(1280, 800)),
  ]) {
    testWidgets('200% text fits on a $name', (tester) async {
      await pumpLogin(tester, size: size, textScale: 2);

      // An overflow is reported as an exception, which would fail the test.
      expect(find.widgetWithText(FilledButton, 'Sign in'), findsOneWidget);
    });
  }
}
