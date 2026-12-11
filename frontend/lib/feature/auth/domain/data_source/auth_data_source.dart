import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';

/// Talks to the API's `/auth` endpoints.
abstract class AuthDataSource {
  //* Login
  Future<UserModel> login({required LogInParam param});
  Future<UserModel> autoLogin();

  //* Logout
  Future<void> logout();
}
