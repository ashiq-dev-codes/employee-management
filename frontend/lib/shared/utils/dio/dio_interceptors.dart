import 'package:corextra/corextra.dart';
import 'package:dio/dio.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/shared/utils/dio/dio_extras.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';

const _authorization = 'Authorization';

/// The one interceptor on `api`. It sends the token, keeps the token a sign-in
/// returns, ends the session when the server rejects the token, and gives every
/// failure a message that is safe to show.
class AppInterceptor extends Interceptor {
  const AppInterceptor();

  static const sessionExpiredMessage =
      'Your session has expired. Please sign in again.';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!isStringEmpty(AppConfig.token)) {
      debugLog('onRequest Token: ${AppConfig.token}');
      options.headers[_authorization] = 'Bearer ${AppConfig.token}';
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) async {
    // Sign-in answers {"data": {"token": "…", "user": {…}}}: keep the token in
    // memory for the next request and on the device for the next launch.
    if (_tokenIn(response.data) case final token?) {
      AppConfig.token = token;
      try {
        await AppStorage.setToken(token);

        debugLog('onResponse Token: ${AppConfig.token}');
      } catch (e) {
        // Still signed in until the app closes; only the next launch asks again.
        debugLog('Could not save the token: $e', level: LogLevel.warning);
      }
    }
    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final message = messageFor(err);

    // 401: the token expired or was revoked. 403: this account may not use the
    // app. Either way the session ends, but only for the token now in use: an
    // old request failing late must not sign out a new session.
    final status = err.response?.statusCode;
    if ((status == 401 || status == 403) && _sentCurrentToken(err)) {
      await DioExtras.endSession(message);
    }

    handler.next(err.copyWith(error: message));
  }

  /// The message to show for [err]: ours for the status codes the user can act
  /// on, otherwise the API's own `message` (spec §4), never raw exception text.
  static String messageFor(DioException err) {
    final response = err.response;
    if (response == null) return DioErrorHandler.getErrorMessage(err);

    return switch (response.statusCode) {
      401 => sessionExpiredMessage,
      429 =>
        'Too many requests in a short time. Wait a minute, then try again.',
      // A server error's details are for the logs, not the screen.
      final status? when status >= 500 =>
        'Something went wrong on our side. Please try again.',
      _ =>
        _serverMessage(response.data) ??
            'The server could not complete the request. Please try again.',
    };
  }

  static String? _tokenIn(Object? body) {
    final data = body is Map ? body['data'] : null;
    final token = data is Map ? data['token'] : null;
    return token is String && token.isNotEmpty ? token : null;
  }

  static String? _serverMessage(Object? body) {
    final message = body is Map ? body['message'] : null;
    return message is String && message.isNotEmpty ? message : null;
  }

  static bool _sentCurrentToken(DioException err) =>
      !isStringEmpty(AppConfig.token) &&
      err.requestOptions.headers[_authorization] == 'Bearer ${AppConfig.token}';
}

extension DioMessage on DioException {
  /// The message to show: the one [AppInterceptor] set, or the same rules
  /// applied here for an error that never went through it.
  String get dioMessage => switch (error) {
    final String message => message,
    _ => AppInterceptor.messageFor(this),
  };
}
