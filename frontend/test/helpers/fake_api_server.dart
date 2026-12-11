import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Stands in for the Laravel API: answers every request with [status] and
/// [body] (by default the spec §4 envelope around [data], plus [meta] for a
/// paged list) and remembers what was sent. Plug it into a Dio client as its
/// `httpClientAdapter`.
class FakeApiServer implements HttpClientAdapter {
  FakeApiServer({
    this.status = 200,
    Object? data,
    Map<String, Object?>? meta,
    String? body,
  }) : body =
           body ??
           jsonEncode({
             'status': status < 400,
             'message': '',
             'meta': ?meta,
             'data': data,
           });

  final int status;
  final String body;
  final requests = <RequestOptions>[];

  RequestOptions get lastRequest => requests.last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
