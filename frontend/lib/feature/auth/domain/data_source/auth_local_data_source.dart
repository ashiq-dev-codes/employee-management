/// Keeps the sign-in token on the device between launches.
abstract class AuthLocalDataSource {
  Future<String?> readToken();

  Future<void> saveToken(String token);

  Future<void> deleteToken();
}
