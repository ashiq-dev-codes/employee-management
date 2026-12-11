import 'package:dio/dio.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: 'employees');

  DioException errorResponse(int status, [Object? body]) =>
      DioException.badResponse(
        statusCode: status,
        requestOptions: request,
        response: Response(
          requestOptions: request,
          statusCode: status,
          data: body,
        ),
      );

  test("shows the backend's message when it sent one", () {
    final error = errorResponse(404, {
      'status': false,
      'message': 'Employee not found.',
      'data': null,
    });

    expect(ErrorHandler.kindOf(error), ErrorKind.server);
    expect(ErrorHandler.getErrorMessage(error), 'Employee not found.');
  });

  test('a server error gets a generic line, never its details', () {
    expect(
      ErrorHandler.getErrorMessage(errorResponse(502, '<html>Bad gateway')),
      'Something went wrong on our side. Please try again.',
    );
  });

  test('a 429 asks the user to wait, not "Too Many Attempts."', () {
    final error = errorResponse(429, {
      'status': false,
      'message': 'Too Many Attempts.',
      'data': null,
    });

    expect(ErrorHandler.kindOf(error), ErrorKind.tooManyRequests);
    expect(
      ErrorHandler.getErrorMessage(error),
      'Too many requests in a short time. Wait a minute, then try again.',
    );
  });

  test('explains a server that is not running', () {
    final error = DioException.connectionError(
      requestOptions: request,
      reason: 'refused',
    );

    expect(ErrorHandler.kindOf(error), ErrorKind.offline);
    expect(
      ErrorHandler.getErrorMessage(error),
      'Could not connect to the server. Please check your network.',
    );
  });

  test('explains a server that is too slow', () {
    final error = DioException.receiveTimeout(
      timeout: const Duration(seconds: 15),
      requestOptions: request,
    );

    expect(ErrorHandler.kindOf(error), ErrorKind.timeout);
    expect(
      ErrorHandler.getErrorMessage(error),
      'The server took too long to respond. Please try again.',
    );
  });

  test('explains a response the app could not read', () {
    expect(ErrorHandler.kindOf(const FormatException()), ErrorKind.badData);
    expect(
      ErrorHandler.getErrorMessage(const FormatException()),
      'The server sent data the app could not read.',
    );
  });

  test('never shows raw exception text for anything else', () {
    expect(
      ErrorHandler.getErrorMessage(StateError('internal detail')),
      'Something went wrong. Please try again.',
    );
  });
}
