part of 'auth_cubit.dart';

/// Who is signed in, which decides the screen: Splash, Login or Home.
sealed class AuthState with CorextraDataClass {
  const AuthState();

  @override
  Map<String, Object?> get fields => const {};
}

/// Splash: checking the token saved on the device.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Splash with Retry: the check couldn't reach the server. The token is kept.
final class AuthAutoLoginFailure extends AuthState {
  const AuthAutoLoginFailure({required this.error});

  final Object error;

  @override
  Map<String, Object?> get fields => {'error': error};
}

/// Login, with an optional note such as "Your session has expired".
final class AuthLoggedOut extends AuthState {
  const AuthLoggedOut({this.message});

  final String? message;

  @override
  Map<String, Object?> get fields => {'message': message};
}

/// Login, signing in.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Login after a failed sign-in: a `422` shows under its field
/// ([fieldErrors]), anything else as a banner.
final class AuthFailure extends AuthState {
  const AuthFailure({required this.error});

  final Object error;

  Map<String, String> get fieldErrors => ErrorHandler.fieldErrors(error);

  @override
  Map<String, Object?> get fields => {'error': error};
}

/// Home.
final class AuthSuccess extends AuthState {
  const AuthSuccess({required this.user});

  final UserModel user;

  @override
  Map<String, Object?> get fields => {'user': user};
}
