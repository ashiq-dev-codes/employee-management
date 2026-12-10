import 'package:dio/dio.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = RequestOptions(path: 'employees');

  test("shows the backend's message when it sent one", () {
    final error = DioException.badResponse(
      statusCode: 404,
      requestOptions: request,
      response: Response(
        requestOptions: request,
        statusCode: 404,
        data: {'status': false, 'message': 'Employee not found.', 'data': null},
      ),
    );

    expect(ErrorHandler.getErrorMessage(error), 'Employee not found.');
  });

  test('explains a server that is not running', () {
    final error = DioException.connectionError(
      requestOptions: request,
      reason: 'refused',
    );

    expect(
      ErrorHandler.getErrorMessage(error),
      'Could not connect to the server. Please check your network.',
    );
  });

  test('explains a response the app could not read', () {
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
