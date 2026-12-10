import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_theme_repo.dart';

void main() {
  test('starts from the saved choice', () {
    final repo = FakeThemeRepo(savedMode: ThemeMode.dark);
    expect(ThemeCubit(repo: repo).state, ThemeMode.dark);
  });

  final repo = FakeThemeRepo();
  blocTest<ThemeCubit, ThemeMode>(
    'a new choice applies at once and is saved',
    build: () => ThemeCubit(repo: repo),
    act: (cubit) => cubit.setMode(ThemeMode.dark),
    expect: () => [ThemeMode.dark],
    verify: (_) => expect(repo.saved, [ThemeMode.dark]),
  );

  final unchanged = FakeThemeRepo();
  blocTest<ThemeCubit, ThemeMode>(
    'picking the current choice does nothing',
    build: () => ThemeCubit(repo: unchanged),
    act: (cubit) => cubit.setMode(ThemeMode.system),
    expect: () => <ThemeMode>[],
    verify: (_) => expect(unchanged.saved, isEmpty),
  );

  blocTest<ThemeCubit, ThemeMode>(
    'the choice still applies when saving fails',
    build: () => ThemeCubit(repo: FakeThemeRepo(failSave: true)),
    act: (cubit) => cubit.setMode(ThemeMode.light),
    expect: () => [ThemeMode.light],
  );
}
