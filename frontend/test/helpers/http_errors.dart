import 'package:dio/dio.dart';

/// A server answer with [status] and the spec §4 envelope; `422` carries
/// [errors] by field.
DioException httpError(
  int status, {
  String message = 'Error.',
  Map<String, List<String>>? errors,
}) {
  final options = RequestOptions(path: 'test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: {
        'status': false,
        'message': message,
        'data': null,
        'errors': ?errors,
      },
    ),
  );
}

final offline = DioException.connectionError(
  requestOptions: RequestOptions(path: 'test'),
  reason: 'refused',
);
