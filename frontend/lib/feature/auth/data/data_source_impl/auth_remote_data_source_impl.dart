import 'package:dio/dio.dart';
import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_remote_data_source.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';

const String loginApi = 'auth/login';
const String meApi = 'auth/me';
const String logoutApi = 'auth/logout';

/// Calls the Laravel API's `/auth` endpoints.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl();

  @override
  Future<SignedIn> login({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    try {
      final Response response = await api.post(
        loginApi,
        data: {
          'email': email.trim().toLowerCase(),
          'password': password,
          'device_name': deviceName,
        },
      );
      final data = response.extractMapData();
      final token = data['token'];
      final user = data['user'];
      if (token is! String || token.isEmpty || user is! Map<String, dynamic>) {
        throw FormatException('Expected a token and a user', data);
      }
      return (token: token, user: UserModel.fromJson(user));
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<UserModel> me() async {
    try {
      final Response response = await api.get(meApi);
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
