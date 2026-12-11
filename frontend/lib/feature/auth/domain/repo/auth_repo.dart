import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';

/// Signing in and out. What `AuthCubit` depends on; tests pass a fake.
abstract class AuthRepo {
  //* Login
  Future<UserModel> login({required LogInParam param});
  Future<UserModel> autoLogin();

  //* Logout
  Future<void> logout();
}
