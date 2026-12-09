import 'package:dio/dio.dart';

/// Reads the payload out of a Laravel response body.
extension ResponseExtensions on Response {
  /// The list under `data` (Laravel's resource collection), or the body itself
  /// when it is already a list. Throws [FormatException] for any other shape,
  /// so a broken response shows an error instead of an empty list.
  List<dynamic> extractListData({String key = 'data'}) {
    final body = data;
    if (body is List) return body;
    if (body is Map && body[key] is List) return body[key] as List;
    throw FormatException('Expected a list under "$key"', body);
  }
}
