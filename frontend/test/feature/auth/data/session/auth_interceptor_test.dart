import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:employee_management/feature/auth/data/session/auth_interceptor.dart';
import 'package:employee_management/feature/auth/data/session/auth_session.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every request with [status] and remembers what was sent.
class _Server implements HttpClientAdapter {
  _Server(this.status);

  final int status;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"status":${status < 400},"message":"","data":null}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late AuthSession session;
  late int expiredEvents;

  Dio client(_Server server) => Dio()
    ..httpClientAdapter = server
    ..interceptors.add(AuthInterceptor(session));

  setUp(() {
    session = AuthSession();
    expiredEvents = 0;
    session.expired.listen((_) => expiredEvents++);
  });

  test('sends the token as a Bearer header', () async {
    final server = _Server(200);
    session.token = 'abc';

    await client(server).get<void>('https://api.test/employees');

    expect(server.lastRequest?.headers['Authorization'], 'Bearer abc');
  });

  test('a 401 for a request with a token ends the session', () async {
    session.token = 'abc';

    await expectLater(
      client(_Server(401)).get<void>('https://api.test/employees'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    expect(session.token, isNull);
    expect(expiredEvents, 1);
  });

  test('a 401 without a token (wrong password) is not an expiry', () async {
    await expectLater(
      client(_Server(401)).post<void>('https://api.test/auth/login'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    expect(expiredEvents, 0);
  });
}
