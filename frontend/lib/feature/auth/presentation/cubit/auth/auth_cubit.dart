import 'dart:async';

import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

/// The app-wide sign-in state. App shows Splash, Login or Home from it.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.repo}) : super(const AuthChecking()) {
    _expired = repo.sessionExpired.listen((_) {
      if (state is AuthSignedIn) {
        emit(const AuthSignedOut(message: sessionExpiredMessage));
      }
    });
  }

  static const sessionExpiredMessage =
      'Your session has expired. Please sign in again.';

  final AuthRepo repo;
  late final StreamSubscription<void> _expired;

  /// On launch and from Retry on the splash: checks the saved token.
  Future<void> restoreSession() async {
    emit(const AuthChecking());
    try {
      final user = await repo.restoreSession();
      if (isClosed) return;
      emit(user == null ? const AuthSignedOut() : AuthSignedIn(user: user));
    } catch (e) {
      if (isClosed) return;
      // A rejected token means sign in again; anything else keeps the token
      // and offers Retry, so a network blip never signs anyone out.
      emit(
        ErrorHandler.kindOf(e) == ErrorKind.unauthorized
            ? const AuthSignedOut(message: sessionExpiredMessage)
            : AuthCheckFailed(error: e),
      );
    }
  }

  /// Called by the login page once [LoginCubit] has signed in.
  void signedIn(UserModel user) => emit(AuthSignedIn(user: user));

  /// Shows Login at once; the server is told in the background.
  Future<void> signOut() async {
    emit(const AuthSignedOut());
    await repo.signOut();
  }

  @override
  Future<void> close() async {
    await _expired.cancel();
    return super.close();
  }
}
