import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth/auth_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth_repo.dart';
import '../../../../helpers/http_errors.dart';

void main() {
  group('restoreSession', () {
    blocTest<AuthCubit, AuthState>(
      'no saved session shows Login',
      build: () => AuthCubit(repo: FakeAuthRepo()),
      act: (cubit) => cubit.restoreSession(),
      expect: () => [const AuthChecking(), const AuthSignedOut()],
    );

    blocTest<AuthCubit, AuthState>(
      'a valid token signs straight in',
      build: () => AuthCubit(repo: FakeAuthRepo(restored: admin)),
      act: (cubit) => cubit.restoreSession(),
      expect: () => [const AuthChecking(), AuthSignedIn(user: admin)],
    );

    blocTest<AuthCubit, AuthState>(
      'a rejected token shows Login with why',
      build: () => AuthCubit(repo: FakeAuthRepo(restoreError: httpError(401))),
      act: (cubit) => cubit.restoreSession(),
      expect: () => [
        const AuthChecking(),
        const AuthSignedOut(message: AuthCubit.sessionExpiredMessage),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'a network failure offers Retry instead of signing out',
      build: () => AuthCubit(repo: FakeAuthRepo(restoreError: offline)),
      act: (cubit) => cubit.restoreSession(),
      expect: () => [const AuthChecking(), AuthCheckFailed(error: offline)],
    );
  });

  final repo = FakeAuthRepo();

  blocTest<AuthCubit, AuthState>(
    'an expired session while signed in goes to Login with why',
    build: () => AuthCubit(repo: repo),
    act: (cubit) async {
      cubit.signedIn(admin);
      repo.expired.add(null);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => [
      AuthSignedIn(user: admin),
      const AuthSignedOut(message: AuthCubit.sessionExpiredMessage),
    ],
  );

  test('signing out shows Login and tells the server', () async {
    final repo = FakeAuthRepo();
    final cubit = AuthCubit(repo: repo)..signedIn(admin);

    await cubit.signOut();

    expect(cubit.state, const AuthSignedOut());
    expect(repo.signOutCalls, 1);
    await cubit.close();
  });
}
