import 'dart:async';

import 'package:employee_management/core/model/user/user_model.dart';
import 'package:employee_management/feature/auth/domain/param/log_in_param.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';

final admin = UserModel(
  id: 1,
  name: 'Admin',
  email: 'admin@example.com',
  role: 'admin',
);

/// Answers sign-in calls from its fields: a value is returned, an error thrown.
class FakeAuthRepo implements AuthRepo {
  FakeAuthRepo({this.autoLoginError, this.loginError});

  Object? autoLoginError;
  Object? loginError;

  /// When set, login waits for it, to see the in-progress state.
  Completer<void>? holdLogin;
  int logoutCalls = 0;

  @override
  Future<UserModel> autoLogin() async {
    if (autoLoginError case final error?) throw error;
    return admin;
  }

  @override
  Future<UserModel> login({required LogInParam param}) async {
    await holdLogin?.future;
    if (loginError case final error?) throw error;
    return admin;
  }

  @override
  Future<void> logout() async => logoutCalls++;
}
