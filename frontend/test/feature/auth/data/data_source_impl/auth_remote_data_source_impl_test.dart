import 'package:dio/dio.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/feature/auth/data/data_source_impl/auth_remote_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_api_server.dart';

void main() {
  final source = AuthRemoteDataSourceImpl();
  late FakeApiServer server;

  // The data source uses the app's one `api` client; only its transport is swapped.
  void answerWith(FakeApiServer fake) => api.httpClientAdapter = server = fake;

  const admin = {
    'id': 1,
    'name': 'Admin',
    'email': 'admin@example.com',
    'role': 'admin',
  };

  test('login posts the cleaned email and device name, then reads the token and user', () async {
    answerWith(
      FakeApiServer(
        data: {
          'token': '1|abc',
          'expires_at': '2026-12-18T10:00:00Z',
          'user': admin,
        },
      ),
    );

    final signedIn = await source.login(
      email: '  Admin@Example.com ',
      password: 'password',
      deviceName: 'macOS',
    );

    expect(server.lastRequest.method, 'POST');
    expect(
      server.lastRequest.uri.toString(),
      '${AppConfig.apiBaseUrl}auth/login',
    );
    expect(server.lastRequest.data, {
      'email': 'admin@example.com',
      'password': 'password',
      'device_name': 'macOS',
    });
    expect(signedIn.token, '1|abc');
    expect(signedIn.user.email, 'admin@example.com');
  });

  test(
    'a login answer without a token is an error, not a silent sign-in',
    () async {
      answerWith(FakeApiServer(data: {'user': admin}));

      await expectLater(
        source.login(email: 'a@b.co', password: 'x', deviceName: 'macOS'),
        throwsA(isA<FormatException>()),
      );
    },
  );

  test('me reads the signed-in user', () async {
    answerWith(FakeApiServer(data: admin));

    final user = await source.me();

    expect(server.lastRequest.method, 'GET');
    expect(server.lastRequest.path, 'auth/me');
    expect(user.name, 'Admin');
  });

  test('logout posts to auth/logout', () async {
    answerWith(FakeApiServer());

    await source.logout();

    expect(server.lastRequest.method, 'POST');
    expect(server.lastRequest.path, 'auth/logout');
  });

  test('an error answer reaches the caller with its status', () async {
    answerWith(FakeApiServer(status: 422));

    await expectLater(
      source.login(email: 'a@b.co', password: 'x', deviceName: 'macOS'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          422,
        ),
      ),
    );
  });
}
