import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_data_source.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';

/// Signs in and out through the API; errors travel up to the cubit.
class AuthRepoImpl implements AuthRepo {
  AuthRepoImpl({required this.remote});

  final AuthDataSource remote;

  @override
  Future<UserModel> login({required LogInParam param}) async {
    try {
      return await remote.login(param: param);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserModel> autoLogin() async {
    try {
      return await remote.autoLogin();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      return await remote.logout();
    } catch (e) {
      rethrow;
    }
  }
}
