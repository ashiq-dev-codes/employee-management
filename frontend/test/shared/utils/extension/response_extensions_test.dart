import 'package:dio/dio.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';
import 'package:flutter_test/flutter_test.dart';

Response<dynamic> _response(Object? data) =>
    Response(requestOptions: RequestOptions(), data: data);

void main() {
  test("reads the list under Laravel's data key", () {
    expect(
      _response({
        'data': [1, 2],
      }).extractListData(),
      [1, 2],
    );
  });

  test('accepts a body that is already a list', () {
    expect(_response([1]).extractListData(), [1]);
  });

  test(
    'throws on any other shape, so the app shows an error, not an empty list',
    () {
      expect(
        () => _response({'message': 'oops'}).extractListData(),
        throwsFormatException,
      );
      expect(
        () => _response('<html>').extractListData(),
        throwsFormatException,
      );
    },
  );
}
