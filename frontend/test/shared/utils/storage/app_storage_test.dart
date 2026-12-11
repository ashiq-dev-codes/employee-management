import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:employee_management/shared/utils/storage/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/storage.dart';

void main() {
  group('token', () {
    setUp(launchStorage);

    test('nothing saved reads as no token', () async {
      expect(await AppStorage.getToken, isNull);
    });

    test('a saved token reads back, and is gone after remove', () async {
      await AppStorage.setToken('1|abc');
      expect(await AppStorage.getToken, '1|abc');

      await AppStorage.removeToken;
      expect(await AppStorage.getToken, isNull);
    });

    test('saving an empty token removes the old one', () async {
      await AppStorage.setToken('1|abc');
      await AppStorage.setToken('');

      expect(await AppStorage.getToken, isNull);
    });

    test('a token saved by an earlier run is found', () async {
      await launchStorage(secure: {LocalStorage.token: '1|kept'});

      expect(await AppStorage.getToken, '1|kept');
    });
  });

  group('theme', () {
    test('nothing saved reads as System', () async {
      await launchStorage();
      expect(AppStorage.getThemeMode, ThemeMode.system);
    });

    test('reads a saved choice', () async {
      await launchStorage(preferences: {LocalStorage.themeMode: 'dark'});
      expect(AppStorage.getThemeMode, ThemeMode.dark);
    });

    test('an unknown or wrong-type value reads as System', () async {
      for (final Object value in ['purple', 42]) {
        await launchStorage(preferences: {LocalStorage.themeMode: value});
        expect(AppStorage.getThemeMode, ThemeMode.system, reason: '$value');
      }
    });

    test('a saved choice is there on the next launch', () async {
      await launchStorage();
      await AppStorage.setThemeMode(ThemeMode.light);

      // The in-memory store keeps its data; only the cache is rebuilt.
      await AppStorage.init();
      expect(AppStorage.getThemeMode, ThemeMode.light);
    });
  });
}
