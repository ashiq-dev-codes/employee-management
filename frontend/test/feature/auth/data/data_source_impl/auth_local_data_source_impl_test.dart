import 'package:employee_management/feature/auth/data/data_source_impl/auth_local_data_source_impl.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = AuthLocalDataSourceImpl();

  // The package's in-memory store, so no Keychain or Keystore is needed.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('nothing saved reads as no token', () async {
    expect(await source.readToken(), isNull);
  });

  test('a saved token reads back, and is gone after delete', () async {
    await source.saveToken('1|abc');
    expect(await source.readToken(), '1|abc');

    await source.deleteToken();
    expect(await source.readToken(), isNull);
  });

  test('a token saved by an earlier run is found', () async {
    FlutterSecureStorage.setMockInitialValues({'auth_token': '1|kept'});

    expect(await source.readToken(), '1|kept');
  });
}
