import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:employee_management/shared/utils/storage/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/storage.dart';

void main() {
  setUp(launchStorage);

  test('starts from the saved choice', () async {
    await launchStorage(preferences: {LocalStorage.themeMode: 'dark'});
    expect(ThemeCubit().state, ThemeMode.dark);
  });

  blocTest<ThemeCubit, ThemeMode>(
    'a new choice applies at once and is saved',
    build: ThemeCubit.new,
    act: (cubit) => cubit.setMode(ThemeMode.dark),
    expect: () => [ThemeMode.dark],
    verify: (_) => expect(AppStorage.getThemeMode, ThemeMode.dark),
  );

  blocTest<ThemeCubit, ThemeMode>(
    'picking the current choice does nothing',
    build: ThemeCubit.new,
    act: (cubit) => cubit.setMode(ThemeMode.system),
    expect: () => <ThemeMode>[],
  );
}
