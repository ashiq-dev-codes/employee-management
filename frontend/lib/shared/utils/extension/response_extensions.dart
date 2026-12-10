import 'package:dio/dio.dart';

/// Reads the payload out of the API envelope: `{"status", "message", "data"}`.
extension ResponseExtensions on Response {
  /// The list under `data`. Throws [FormatException] for any other shape, so a
  /// broken response shows an error instead of a silently empty list.
  List<dynamic> extractListData() {
    final body = data;
    if (body is Map && body['data'] is List) return body['data'] as List;
    throw FormatException(
      'Expected the API envelope with a list in "data"',
      body,
    );
  }
}
