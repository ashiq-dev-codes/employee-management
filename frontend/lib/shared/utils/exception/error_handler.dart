import 'package:dio/dio.dart';
import 'package:employee_management/shared/utils/dio/dio_interceptors.dart';

/// Why a request failed, as far as the user needs to know.
enum ErrorKind {
  offline,
  timeout,
  unauthorized,
  tooManyRequests,
  server,
  badData,
  unknown,
}

/// Turns any error a cubit catches into a cause (for the icon) and a message
/// that is safe to show. Raw exception text never reaches the screen.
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
    DioException(response: Response(statusCode: 401 || 403)) =>
      ErrorKind.unauthorized,
    DioException(response: Response(statusCode: 429)) =>
      ErrorKind.tooManyRequests,
    DioException(response: Response()) => ErrorKind.server,
    FormatException() => ErrorKind.badData,
    _ => ErrorKind.unknown,
  };

  /// The message to show: for an API call, the one `AppInterceptor` set.
  static String getErrorMessage(Object error) => switch (error) {
    DioException() => error.dioMessage,
    FormatException() => 'The server sent data the app could not read.',
    _ => 'Something went wrong. Please try again.',
  };

  /// The first message for each field of a `422`, keyed by the API's field
  /// name (`email`, `joining_date`, ...). Empty for any other error.
  static Map<String, String> fieldErrors(Object error) {
    if (error case DioException(
      response: Response(statusCode: 422, data: {'errors': final Map errors}),
    )) {
      return {
        for (final MapEntry(:key, :value) in errors.entries)
          if (key is String && value is List && value.firstOrNull is String)
            key: value.first as String,
      };
    }
    return const {};
  }
}
