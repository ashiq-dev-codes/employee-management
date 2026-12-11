import 'package:dio/dio.dart';
import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_data_source.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';

const String loginApi = 'auth/login';
const String autoLoginApi = 'auth/me';
const String logoutApi = 'auth/logout';

/// Calls the Laravel API's `/auth` endpoints. `AppInterceptor` keeps the token
/// the login answer carries, so this only reads the user.
class AuthDataSourceImpl implements AuthDataSource {
  @override
  Future<UserModel> login({required LogInParam param}) async {
    try {
      final Response response = await api.post(loginApi, data: param.toJson());
      final data = response.extractMapData();
      final user = data['user'];
      if (data['token'] is! String || user is! Map<String, dynamic>) {
        throw FormatException('Expected a token and a user', data);
      }
      return UserModel.fromJson(user);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserModel> autoLogin() async {
    try {
      final Response response = await api.get(autoLoginApi);
      return UserModel.fromJson(response.extractMapData());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await api.post(logoutApi);
    } catch (e) {
      rethrow;
    }
  }
}
