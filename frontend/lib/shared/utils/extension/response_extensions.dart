import 'package:dio/dio.dart';

/// Reads the payload out of the API envelope: `{"status", "message", "data"}`,
/// plus `meta` on a paged list.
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

  /// The object under `data`. Throws [FormatException] for any other shape.
  Map<String, dynamic> extractMapData() {
    final body = data;
    if (body is Map && body['data'] is Map<String, dynamic>) {
      return body['data'] as Map<String, dynamic>;
    }
    throw FormatException(
      'Expected the API envelope with an object in "data"',
      body,
    );
  }

  /// Where a page sits: `meta` next to `data` on a paged list. Throws
  /// [FormatException] when it's missing, so paging never guesses.
  Map<String, dynamic> extractMeta() {
    final body = data;
    if (body is Map && body['meta'] is Map<String, dynamic>) {
      return body['meta'] as Map<String, dynamic>;
    }
    throw FormatException('Expected the API envelope with "meta"', body);
  }
}
