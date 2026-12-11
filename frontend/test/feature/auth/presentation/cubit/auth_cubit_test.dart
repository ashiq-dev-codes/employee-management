import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth_repo.dart';
import '../../../../helpers/http_errors.dart';
import '../../../../helpers/storage.dart';

void main() {
  const param = LogInParam(email: 'admin@example.com', password: 'x');

  setUp(launchStorage);

  group('autoLogin', () {
    blocTest<AuthCubit, AuthState>(
      'no saved token shows Login',
      build: () => AuthCubit(repo: FakeAuthRepo()),
      act: (cubit) => cubit.autoLogin(),
      expect: () => [const AuthLoggedOut()],
    );

    blocTest<AuthCubit, AuthState>(
      'a valid token signs straight in',
      setUp: () => AppConfig.token = 'abc',
      build: () => AuthCubit(repo: FakeAuthRepo()),
      act: (cubit) => cubit.autoLogin(),
      expect: () => [AuthSuccess(user: admin)],
    );

    blocTest<AuthCubit, AuthState>(
      'a rejected token shows Login with why',
      setUp: () => AppConfig.token = 'abc',
      build: () =>
          AuthCubit(repo: FakeAuthRepo(autoLoginError: httpError(401))),
      act: (cubit) => cubit.autoLogin(),
      expect: () => [
        isA<AuthLoggedOut>().having((s) => s.message, 'message', isNotNull),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'a network failure offers Retry instead of signing out',
      setUp: () => AppConfig.token = 'abc',
      build: () => AuthCubit(repo: FakeAuthRepo(autoLoginError: offline)),
      act: (cubit) => cubit.autoLogin(),
      expect: () => [AuthAutoLoginFailure(error: offline)],
      verify: (_) => expect(AppConfig.token, 'abc'),
    );
  });

  group('login', () {
    blocTest<AuthCubit, AuthState>(
      'signs in',
      build: () => AuthCubit(repo: FakeAuthRepo()),
      act: (cubit) => cubit.login(param: param),
      expect: () => [const AuthLoading(), AuthSuccess(user: admin)],
    );

    test('a 422 is reported under its field, and typing clears it', () async {
      final error = httpError(
        422,
        errors: {
          'email': ['These credentials do not match our records.'],
        },
      );
      final cubit = AuthCubit(repo: FakeAuthRepo(loginError: error));

      await cubit.login(param: param);

      final state = cubit.state as AuthFailure;
      expect(state.fieldErrors, {
        'email': 'These credentials do not match our records.',
      });
      cubit.clearError();
      expect(cubit.state, const AuthLoggedOut());
      await cubit.close();
    });
  });

  test('logout shows Login, tells the server and forgets the token', () async {
    await launchStorage(token: 'abc');
    await AppStorage.setToken('abc');
    final repo = FakeAuthRepo();
    final cubit = AuthCubit(repo: repo);
    await cubit.autoLogin();

    await cubit.logout();

    expect(cubit.state, const AuthLoggedOut());
    expect(repo.logoutCalls, 1);
    expect(AppConfig.token, isNull);
    expect(await AppStorage.getToken, isNull);
    await cubit.close();
  });

  blocTest<AuthCubit, AuthState>(
    'an ended session while signed in goes to Login with why',
    setUp: () => AppConfig.token = 'abc',
    build: () => AuthCubit(repo: FakeAuthRepo()),
    act: (cubit) async {
      await cubit.autoLogin();
      cubit.sessionEnded('Your session has expired. Please sign in again.');
    },
    expect: () => [
      AuthSuccess(user: admin),
      const AuthLoggedOut(
        message: 'Your session has expired. Please sign in again.',
      ),
    ],
  );
}
