import 'package:dio/dio.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';
import 'package:flutter_test/flutter_test.dart';

Response<dynamic> _response(Object? data) =>
    Response(requestOptions: RequestOptions(), data: data);

void main() {
  test('reads the list in the envelope', () {
    final response = _response({
      'status': true,
      'message': 'Employees retrieved successfully.',
      'data': [1, 2],
    });

    expect(response.extractListData(), [1, 2]);
  });

  test(
    'throws on any other shape, so the app shows an error, not an empty list',
    () {
      expect(
        () =>
            _response({'status': false, 'message': 'oops', 'data': null})
                .extractListData(),
        throwsFormatException,
      );
      expect(() => _response([1]).extractListData(), throwsFormatException);
      expect(
        () => _response('<html>').extractListData(),
        throwsFormatException,
      );
    },
  );
}
