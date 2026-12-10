import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/feature/auth/presentation/cubit/login/login_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth_repo.dart';
import '../../../../helpers/http_errors.dart';

void main() {
  blocTest<LoginCubit, LoginState>(
    'signs in',
    build: () => LoginCubit(repo: FakeAuthRepo()),
    act: (cubit) => cubit.signIn(email: 'admin@example.com', password: 'x'),
    expect: () => [const LoginSubmitting(), LoginSuccess(user: admin)],
  );

  test('a 422 is reported under its field', () async {
    final error = httpError(
      422,
      errors: {
        'email': ['These credentials do not match our records.'],
      },
    );
    final cubit = LoginCubit(repo: FakeAuthRepo(signInError: error));

    await cubit.signIn(email: 'a@b.co', password: 'wrong');

    final state = cubit.state as LoginFailure;
    expect(state.fieldErrors, {
      'email': 'These credentials do not match our records.',
    });
    cubit.clearError();
    expect(cubit.state, const LoginIdle());
  });
}
