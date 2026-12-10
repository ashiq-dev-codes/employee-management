import 'package:employee_management/feature/auth/domain/data_source/auth_local_data_source.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keeps the token in the platform's secure storage: Keychain on iOS and
/// macOS, Keystore-encrypted storage on Android, browser storage on web.
class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl();

  static const _key = 'auth_token';

  // The legacy macOS keychain needs no Keychain Sharing entitlement or
  // provisioning profile, so the app runs on any Mac.
  static const _storage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _key);
}
