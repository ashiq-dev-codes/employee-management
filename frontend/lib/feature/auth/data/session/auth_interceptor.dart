import 'package:dio/dio.dart';
import 'package:employee_management/feature/auth/data/session/auth_session.dart';

/// Sends the token on every request (`Authorization: Bearer ...`) and ends
/// the session when the server answers 401 to a request that carried one.
class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._session);

  static const _header = 'Authorization';

  final AuthSession _session;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_session.token case final token?) {
      options.headers[_header] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sentToken = err.requestOptions.headers.containsKey(_header);
    if (err.response?.statusCode == 401 && sentToken) _session.expire();
    handler.next(err);
  }
}
