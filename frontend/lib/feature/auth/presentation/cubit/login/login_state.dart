part of 'login_cubit.dart';

/// The sign-in request from the login form.
sealed class LoginState with CorextraDataClass {
  const LoginState();

  @override
  Map<String, Object?> get fields => const {};
}

final class LoginIdle extends LoginState {
  const LoginIdle();
}

final class LoginSubmitting extends LoginState {
  const LoginSubmitting();
}

final class LoginSuccess extends LoginState {
  const LoginSuccess({required this.user});

  final UserModel user;

  @override
  Map<String, Object?> get fields => {'user': user};
}

/// A `422` is shown under its field ([fieldErrors]); anything else as a banner.
final class LoginFailure extends LoginState {
  const LoginFailure({required this.error});

  final Object error;

  Map<String, String> get fieldErrors => ErrorHandler.fieldErrors(error);

  @override
  Map<String, Object?> get fields => {'error': error};
}
