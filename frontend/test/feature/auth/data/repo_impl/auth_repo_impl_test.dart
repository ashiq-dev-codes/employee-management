import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/data/repo_impl/auth_repo_impl.dart';
import 'package:employee_management/feature/auth/data/session/auth_session.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_local_data_source.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_auth_repo.dart';
import '../../../../helpers/http_errors.dart';

class _Remote implements AuthRemoteDataSource {
  Object? meError;
  Object? logoutError;
  int meCalls = 0;

  @override
  Future<SignedIn> login({
    required String email,
    required String password,
    required String deviceName,
  }) async => (token: 'new-token', user: admin);

  @override
  Future<UserModel> me() async {
    meCalls++;
    if (meError case final error?) throw error;
    return admin;
  }

  @override
  Future<void> logout() async {
    if (logoutError case final error?) throw error;
  }
}

class _Local implements AuthLocalDataSource {
  _Local([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> deleteToken() async => token = null;
}

void main() {
  late _Remote remote;
  late AuthSession session;

  AuthRepoImpl repo(_Local local) =>
      AuthRepoImpl(remote: remote, local: local, session: session);

  setUp(() {
    remote = _Remote();
    session = AuthSession();
  });

  test('no saved token: signed out, without calling the server', () async {
    expect(await repo(_Local()).restoreSession(), isNull);
    expect(remote.meCalls, 0);
  });

  test('a saved token is checked with /me and used from then on', () async {
    expect(await repo(_Local('saved')).restoreSession(), admin);
    expect(session.token, 'saved');
  });

  test('a rejected token is deleted', () async {
    final local = _Local('saved');
    remote.meError = httpError(401);

    await expectLater(repo(local).restoreSession(), throwsA(anything));
    expect(local.token, isNull);
    expect(session.token, isNull);
  });

  test('a network failure keeps the token for Retry', () async {
    final local = _Local('saved');
    remote.meError = offline;

    await expectLater(repo(local).restoreSession(), throwsA(anything));
    expect(local.token, 'saved');
  });

  test('signing in saves the token on the device and in the session', () async {
    final local = _Local();

    expect(await repo(local).signIn(email: 'a@b.co', password: 'x'), admin);
    expect(local.token, 'new-token');
    expect(session.token, 'new-token');
  });

  test('signing out forgets the token even offline', () async {
    final local = _Local('saved');
    session.token = 'saved';
    remote.logoutError = offline;

    await repo(local).signOut();

    expect(local.token, isNull);
    expect(session.token, isNull);
  });

  test('an expired session deletes the saved token, once', () async {
    final local = _Local('saved');
    session.token = 'saved';
    final events = <void>[];
    final sub = repo(local).sessionExpired.listen(events.add);

    session
      ..expire()
      ..expire();
    await Future<void>.delayed(Duration.zero);

    expect(events, hasLength(1));
    expect(local.token, isNull);
    await sub.cancel();
  });
}
