import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/data/session/auth_session.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_local_data_source.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_remote_data_source.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter/foundation.dart';

/// Signs in against the API and keeps the token on the device and in [session].
class AuthRepoImpl implements AuthRepo {
  AuthRepoImpl({
    required this.remote,
    required this.local,
    required this.session,
  });

  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;
  final AuthSession session;

  @override
  Future<UserModel?> restoreSession() async {
    final token = await local.readToken();
    if (token == null || token.isEmpty) return null;
    session.token = token;
    try {
      return await remote.me();
    } catch (e) {
      if (ErrorHandler.kindOf(e) == ErrorKind.unauthorized) await _forget();
      rethrow;
    }
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final (:token, :user) = await remote.login(
      email: email,
      password: password,
      deviceName: _deviceName,
    );
    await local.saveToken(token);
    session.token = token;
    return user;
  }

  @override
  Future<void> signOut() async {
    try {
      await remote.logout();
    } catch (_) {
      // Best effort: signing out must work offline too, and the token
      // expires on the server by itself.
    }
    await _forget();
  }

  // The interceptor already cleared the in-memory token; delete the saved one
  // before anyone hears about it.
  @override
  Stream<void> get sessionExpired =>
      session.expired.asyncMap((_) => local.deleteToken());

  Future<void> _forget() async {
    session.token = null;
    await local.deleteToken();
  }

  // Names the token on the server, so an admin can tell their sessions apart.
  static String get _deviceName {
    if (kIsWeb) return 'Web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.android => 'Android',
      TargetPlatform.macOS => 'macOS',
      final platform => platform.name,
    };
  }
}
