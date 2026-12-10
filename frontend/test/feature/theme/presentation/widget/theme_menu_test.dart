import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/feature/theme/presentation/widget/theme_menu.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_theme_repo.dart';

void main() {
  // The same wiring as App: the cubit above MaterialApp drives themeMode.
  Future<void> pumpApp(WidgetTester tester, FakeThemeRepo repo) {
    return tester.pumpWidget(
      BlocProvider(
        create: (_) => ThemeCubit(repo: repo),
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (_, mode) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: mode,
            home: Scaffold(appBar: AppBar(actions: const [ThemeMenu()])),
          ),
        ),
      ),
    );
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(ThemeMenu))).brightness;

  testWidgets('System follows the device', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester, FakeThemeRepo());

    expect(brightness(tester), Brightness.dark);
    expect(find.byIcon(LucideIcons.monitor), findsOneWidget);
  });

  testWidgets('picking Dark turns the app dark, saves it and ticks it', (
    tester,
  ) async {
    final repo = FakeThemeRepo();
    await pumpApp(tester, repo);
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.byTooltip('Theme: System'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(brightness(tester), Brightness.dark);
    expect(find.byIcon(LucideIcons.moon), findsOneWidget);
    expect(repo.saved, [ThemeMode.dark]);

    await tester.tap(find.byTooltip('Theme: Dark'));
    await tester.pumpAndSettle();
    final darkItem = tester.widget<CheckedPopupMenuItem<ThemeMode>>(
      find.ancestor(
        of: find.text('Dark'),
        matching: find.byType(CheckedPopupMenuItem<ThemeMode>),
      ),
    );
    expect(darkItem.checked, isTrue);
  });
}
