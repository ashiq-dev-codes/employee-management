import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/utils/dio/dio_interceptors.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_api_server.dart';
import '../../../helpers/fake_auth_repo.dart';
import '../../../helpers/storage.dart';

const _url = 'https://api.test/employees';

void main() {
  late AuthCubit auth;

  Dio client(HttpClientAdapter server) => Dio()
    ..httpClientAdapter = server
    ..interceptors.add(const AppInterceptor());

  String envelope(String message) =>
      jsonEncode({'status': false, 'message': message, 'data': null});

  /// Signed in as the admin with [token], in memory and on the device.
  Future<void> signIn(String token) async {
    await launchStorage(token: token);
    await AppStorage.setToken(token);
    await auth.autoLogin();
  }

  setUp(() async {
    await launchStorage();
    auth = AuthCubit(repo: FakeAuthRepo());
    sl.registerSingleton(auth);
  });

  tearDown(() async {
    await sl.reset();
    await auth.close();
  });

  group('the token', () {
    test('is sent as a Bearer header when signed in', () async {
      await signIn('abc');
      final server = FakeApiServer();

      await client(server).get<void>(_url);

      expect(server.lastRequest.headers['Authorization'], 'Bearer abc');
    });

    test('is not sent when signed out', () async {
      final server = FakeApiServer();

      await client(server).get<void>(_url);

      expect(server.lastRequest.headers, isNot(contains('Authorization')));
    });

    test('from a sign-in answer is kept in memory and on the device', () async {
      await client(FakeApiServer(data: {'token': '1|new', 'user': admin.json}))
          .post<void>('https://api.test/auth/login');

      expect(AppConfig.token, '1|new');
      expect(await AppStorage.getToken, '1|new');
    });
  });

  group('the session', () {
    test('ends on a 401 for the token in use', () async {
      await signIn('abc');

      await expectLater(
        client(FakeApiServer(status: 401)).get<void>(_url),
        throwsA(isA<DioException>()),
      );

      expect(AppConfig.token, isNull);
      expect(await AppStorage.getToken, isNull);
      expect(
        auth.state,
        const AuthLoggedOut(message: AppInterceptor.sessionExpiredMessage),
      );
    });

    test("ends on a 403 with the server's reason", () async {
      await signIn('abc');
      final server = FakeApiServer(
        status: 403,
        body: envelope('Only admins can use this app.'),
      );

      await expectLater(
        client(server).get<void>(_url),
        throwsA(isA<DioException>()),
      );

      expect(AppConfig.token, isNull);
      expect(
        auth.state,
        const AuthLoggedOut(message: 'Only admins can use this app.'),
      );
    });

    test('is kept on a 401 without a token (a sign-in attempt)', () async {
      await expectLater(
        client(FakeApiServer(status: 401))
            .post<void>('https://api.test/auth/login'),
        throwsA(isA<DioException>()),
      );

      expect(auth.state, const AuthInitial(), reason: 'nothing changed');
    });

    test('is kept when an old token fails after a new sign-in', () async {
      await signIn('old');

      await expectLater(
        client(_SignsInMeanwhile('new')).get<void>(_url),
        throwsA(isA<DioException>()),
      );

      expect(AppConfig.token, 'new');
      expect(auth.state, isA<AuthSuccess>());
    });
  });

  group('every failure gets a message that is safe to show', () {
    Future<String?> messageFor(FakeApiServer server) async {
      try {
        await client(server).get<void>(_url);
      } on DioException catch (e) {
        return e.dioMessage;
      }
      return null;
    }

    test("the API's own message", () async {
      expect(
        await messageFor(
          FakeApiServer(status: 404, body: envelope('Employee not found.')),
        ),
        'Employee not found.',
      );
    });

    test('a 429 asks the user to wait, not "Too Many Attempts."', () async {
      expect(
        await messageFor(
          FakeApiServer(status: 429, body: envelope('Too Many Attempts.')),
        ),
        'Too many requests in a short time. Wait a minute, then try again.',
      );
    });

    test("a server error never shows the server's details", () async {
      expect(
        await messageFor(
          FakeApiServer(status: 500, body: envelope('SQLSTATE[HY000] ...')),
        ),
        'Something went wrong on our side. Please try again.',
      );
    });

    test('an answer without a message gets a generic line', () async {
      expect(
        await messageFor(
          FakeApiServer(status: 418, body: jsonEncode({'error': 'teapot'})),
        ),
        'The server could not complete the request. Please try again.',
      );
    });

    test('no answer at all uses corextra\'s network message', () {
      final error = DioException.connectionError(
        requestOptions: RequestOptions(path: 'employees'),
        reason: 'refused',
      );

      expect(
        error.dioMessage,
        'Could not connect to the server. Please check your network.',
      );
    });
  });
}

/// Answers 401, but only after the admin signed in again as [newToken]
/// while the request was in flight.
class _SignsInMeanwhile extends FakeApiServer {
  _SignsInMeanwhile(this.newToken) : super(status: 401);

  final String newToken;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    AppConfig.token = newToken;
    return super.fetch(options, requestStream, cancelFuture);
  }
}
