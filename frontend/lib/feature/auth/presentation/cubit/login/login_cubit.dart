import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'login_state.dart';

/// Signs in with the login form's email and password.
class LoginCubit extends Cubit<LoginState> {
  LoginCubit({required this.repo}) : super(const LoginIdle());

  final AuthRepo repo;

  Future<void> signIn({required String email, required String password}) async {
    if (state is LoginSubmitting) return;
    emit(const LoginSubmitting());
    try {
      final user = await repo.signIn(email: email, password: password);
      if (!isClosed) emit(LoginSuccess(user: user));
    } catch (e) {
      if (!isClosed) emit(LoginFailure(error: e));
    }
  }

  /// Typing after a failed sign-in clears the old error.
  void clearError() {
    if (state is LoginFailure) emit(const LoginIdle());
  }
}
