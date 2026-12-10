import 'package:corextra/corextra.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/employee/presentation/page/employee_list_page.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The MaterialApp: themes (with the user's light/dark choice), debug tools
/// and the one page.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ThemeCubit>(),
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp(
          title: 'Employee Management',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          themeAnimationStyle: _themeAnimation(context),
          builder: (context, child) => GestureDetector(
            // Tapping outside the search field closes the keyboard, on every page.
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: CorextraDevToolsOverlay(
              enabled: AppConfig.isDevToolsEnabled,
              child: child!,
            ),
          ),
          home: const EmployeeListPage(),
        ),
      ),
    );
  }

  // A soft cross-fade between light and dark. This sits above MaterialApp's
  // MediaQuery, so "reduce motion" is read from the platform directly.
  AnimationStyle _themeAnimation(BuildContext context) {
    final reduceMotion = View.of(context)
        .platformDispatcher
        .accessibilityFeatures
        .disableAnimations;
    return reduceMotion
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: kDurationSlow,
            curve: Curves.easeInOut,
          );
  }
}
