import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// A fresh "app launch" on in-memory stores (no Keychain, Keystore or disk):
/// [preferences] and [secure] hold what earlier runs saved. Signed out unless
/// [token] is given.
Future<void> launchStorage({
  Map<String, Object> preferences = const {},
  Map<String, String> secure = const {},
  String? token,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData(preferences);
  FlutterSecureStorage.setMockInitialValues(Map.of(secure));
  await AppStorage.init();
  AppConfig.token = token;
}
