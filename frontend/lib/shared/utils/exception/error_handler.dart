import 'package:dio/dio.dart';

/// Why a request failed, as far as the user needs to know.
enum ErrorKind { offline, timeout, tooManyRequests, server, badData, unknown }

/// Turns any error a cubit catches into a cause and a message that is safe to
/// show the user. Raw exception text never reaches the screen.
abstract final class ErrorHandler {
  static ErrorKind kindOf(Object error) => switch (error) {
    DioException(
      type: DioExceptionType.connectionError ||
          DioExceptionType.connectionTimeout,
    ) =>
      ErrorKind.offline,
    DioException(
      type: DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout,
    ) =>
      ErrorKind.timeout,
    DioException(response: Response(statusCode: 429)) =>
      ErrorKind.tooManyRequests,
    DioException(response: Response()) => ErrorKind.server,
    FormatException() => ErrorKind.badData,
    _ => ErrorKind.unknown,
  };

  static String getErrorMessage(Object error) => switch (kindOf(error)) {
    ErrorKind.offline => 'Check your internet connection and that the server is running, then try again.',
    ErrorKind.timeout =>
      'The server is taking too long to answer. Try again in a moment.',
    ErrorKind.tooManyRequests =>
      'Too many requests in a short time. Wait a minute, then try again.',
    ErrorKind.server =>
      _serverMessage(error) ??
          'The server could not complete the request. Please try again.',
    ErrorKind.badData => 'The server sent data the app could not read.',
    ErrorKind.unknown => 'Something went wrong. Please try again.',
  };

  // The backend's envelope carries a `message` written for people (spec §4).
  static String? _serverMessage(Object error) {
    final data = error is DioException ? error.response?.data : null;
    final message = data is Map ? data['message'] : null;
    return message is String && message.isNotEmpty ? message : null;
  }
}
