import 'package:employee_management/core/model/user/user_model.dart';

/// A successful sign-in: the token to send from now on, and who it belongs to.
typedef SignedIn = ({String token, UserModel user});

/// Talks to the API's `/auth` endpoints.
abstract class AuthRemoteDataSource {
  Future<SignedIn> login({
    required String email,
    required String password,
    required String deviceName,
  });

  /// The user the current token belongs to.
  Future<UserModel> me();

  /// Revokes the current token on the server.
  Future<void> logout();
}
