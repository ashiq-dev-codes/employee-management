import 'package:employee_management/core/model/user/user_model.dart';

/// Signing in and out, and keeping the session between launches. What the
/// auth cubits depend on; tests pass a fake that implements it.
abstract class AuthRepo {
  /// The admin for the token saved on the device, or null when there is none.
  /// Throws when the check fails; a token the server rejects (401 / 403) is
  /// deleted before the error is rethrown.
  Future<UserModel?> restoreSession();

  /// Signs in and saves the token on the device.
  Future<UserModel> signIn({required String email, required String password});

  /// Revokes the token on the server (best effort) and deletes it here.
  Future<void> signOut();

  /// Fires when the server rejects the token after sign-in. The token is
  /// already deleted when a listener hears it.
  Stream<void> get sessionExpired;
}
