import 'package:corextra/corextra.dart';
import 'package:dio/dio.dart';

/// Turns any error a cubit catches into a message that is safe to show the user.
abstract final class ErrorHandler {
  static String getErrorMessage(Object error) => switch (error) {
    DioException() => _dioMessage(error),
    FormatException() => 'The server sent data the app could not read.',
    _ => 'Something went wrong. Please try again.',
  };

  // The backend's `{"message": "..."}` when it sent one, otherwise a friendly
  // message for network problems (timeouts, server not running).
  static String _dioMessage(DioException error) {
    final data = error.response?.data;
    final message = data is Map ? data['message'] : null;
    return message is String && message.isNotEmpty
        ? message
        : DioErrorHandler.getErrorMessage(error);
  }
}
