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

  test('reads an object in the envelope, and throws on anything else', () {
    expect(
      _response({
        'status': true,
        'message': 'Employee added successfully.',
        'data': {'id': 7},
      }).extractMapData(),
      {'id': 7},
    );
    expect(
      () => _response({
        'data': [1],
      }).extractMapData(),
      throwsFormatException,
    );
    expect(() => _response('<html>').extractMapData(), throwsFormatException);
  });

  test('reads meta next to data on a paged list, and throws without it', () {
    expect(
      _response({
        'status': true,
        'meta': {'current_page': 1, 'last_page': 7},
        'data': [1],
      }).extractMeta(),
      {'current_page': 1, 'last_page': 7},
    );
    expect(
      () => _response({
        'status': true,
        'data': [1],
      }).extractMeta(),
      throwsFormatException,
    );
    expect(() => _response('<html>').extractMeta(), throwsFormatException);
  });
}
