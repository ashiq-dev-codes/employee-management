import 'dart:async';

import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';

final admin = UserModel(
  id: 1,
  name: 'Admin',
  email: 'admin@example.com',
  role: 'admin',
);

/// Answers sign-in calls from its fields: a value is returned, an error thrown.
class FakeAuthRepo implements AuthRepo {
  FakeAuthRepo({this.restored, this.restoreError, this.signInError});

  UserModel? restored;
  Object? restoreError;
  Object? signInError;

  /// When set, sign-in waits for it, to see the in-progress state.
  Completer<void>? holdSignIn;
  int signOutCalls = 0;
  final expired = StreamController<void>.broadcast();

  @override
  Future<UserModel?> restoreSession() async {
    if (restoreError case final error?) throw error;
    return restored;
  }

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    await holdSignIn?.future;
    if (signInError case final error?) throw error;
    return admin;
  }

  @override
  Future<void> signOut() async => signOutCalls++;

  @override
  Stream<void> get sessionExpired => expired.stream;
}
