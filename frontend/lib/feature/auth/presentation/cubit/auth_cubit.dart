import 'package:corextra/corextra.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

/// The app-wide sign-in state: auto-login, login and logout. App shows
/// Splash, Login or Home from it.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.repo}) : super(const AuthInitial());

  final AuthRepo repo;

  /// The signed-in admin, or null.
  UserModel? get user => switch (state) {
    AuthSuccess(:final user) => user,
    _ => null,
  };

  /// On launch (from the splash) and from Retry: checks the saved token.
  Future<void> autoLogin() async {
    if (state is! AuthInitial) emit(const AuthInitial());
    if (isStringEmpty(AppConfig.token)) {
      emit(const AuthLoggedOut());
      return;
    }

    try {
      final result = await repo.autoLogin();
      if (!isClosed) emit(AuthSuccess(user: result));
    } catch (e) {
      // A rejected token was already handled by AppInterceptor, which ends
      // the session. Anything else keeps the token and offers Retry, so a
      // network blip never signs anyone out.
      if (isClosed || state is! AuthInitial) return;
      emit(
        ErrorHandler.kindOf(e) == ErrorKind.unauthorized
            ? AuthLoggedOut(message: ErrorHandler.getErrorMessage(e))
            : AuthAutoLoginFailure(error: e),
      );
    }
  }

  Future<void> login({required LogInParam param}) async {
    if (state is AuthLoading) return;
    emit(const AuthLoading());

    try {
      final result = await repo.login(param: param);
      if (!isClosed) emit(AuthSuccess(user: result));
    } catch (e) {
      if (!isClosed) emit(AuthFailure(error: e));
    }
  }

  /// Typing after a failed sign-in clears the old error.
  void clearError() {
    if (state is AuthFailure) emit(const AuthLoggedOut());
  }

  /// Shows Login at once; the server is told in the background and the token
  /// is forgotten even when it can't be reached.
  Future<void> logout() async {
    final token = AppConfig.token;
    emit(const AuthLoggedOut());

    try {
      await repo.logout();
    } catch (_) {
      // Best effort: signing out must work offline too, and the token
      // expires on the server by itself.
    }

    // A new sign-in may have happened meanwhile; keep its token.
    if (AppConfig.token != token) return;
    AppConfig.token = null;
    await AppStorage.removeToken;
  }

  /// Called by `DioExtras` once the server rejected the token.
  void sessionEnded(String message) {
    if (state is AuthSuccess || state is AuthInitial) {
      emit(AuthLoggedOut(message: message));
    }
  }
}
