import 'package:employee_management/feature/theme/data/repo_impl/theme_repo_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  // A fresh "app launch" on whatever the store holds.
  Future<ThemeRepoImpl> launch() async => ThemeRepoImpl(
    await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: {ThemeRepoImpl.key},
      ),
    ),
  );

  void storeHolds(Map<String, Object> data) =>
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(data);

  test('nothing saved reads as System', () async {
    storeHolds({});
    expect((await launch()).savedMode, ThemeMode.system);
  });

  test('reads a saved choice', () async {
    storeHolds({ThemeRepoImpl.key: 'dark'});
    expect((await launch()).savedMode, ThemeMode.dark);
  });

  test('an unknown or wrong-type value reads as System', () async {
    for (final Object value in ['purple', 42]) {
      storeHolds({ThemeRepoImpl.key: value});
      expect((await launch()).savedMode, ThemeMode.system, reason: '$value');
    }
  });

  test('a saved choice is there on the next launch', () async {
    storeHolds({});
    await (await launch()).saveMode(ThemeMode.light);

    expect((await launch()).savedMode, ThemeMode.light);
  });
}
