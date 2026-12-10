part of 'auth_cubit.dart';

/// Who is signed in, which decides the screen: Splash, Login or Home.
sealed class AuthState with CorextraDataClass {
  const AuthState();

  @override
  Map<String, Object?> get fields => const {};
}

/// Splash: checking the token saved on the device.
final class AuthChecking extends AuthState {
  const AuthChecking();
}

/// Splash with Retry: the check couldn't reach the server. The token is kept.
final class AuthCheckFailed extends AuthState {
  const AuthCheckFailed({required this.error});

  final Object error;

  @override
  Map<String, Object?> get fields => {'error': error};
}

/// Login, with an optional note such as "Your session has expired".
final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.message});

  final String? message;

  @override
  Map<String, Object?> get fields => {'message': message};
}

final class AuthSignedIn extends AuthState {
  const AuthSignedIn({required this.user});

  final UserModel user;

  @override
  Map<String, Object?> get fields => {'user': user};
}
