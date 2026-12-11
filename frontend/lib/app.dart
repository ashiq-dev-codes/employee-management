import 'package:corextra/corextra.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/feature/auth/presentation/page/login_page.dart';
import 'package:employee_management/feature/auth/presentation/page/splash_page.dart';
import 'package:employee_management/feature/home/presentation/page/home_page.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// The MaterialApp: themes (with the user's light/dark choice), debug tools,
/// and the sign-in gate that picks Splash, Login or Home.
class App extends StatelessWidget {
  const App({super.key});

  static final _navigatorKey = GlobalKey<NavigatorState>();
  static final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ThemeCubit>()),
        // One for the whole app (see auth_injection); the splash starts it.
        BlocProvider.value(value: sl<AuthCubit>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp(
          title: 'Employee Management',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          themeAnimationStyle: _themeAnimation(context),
          builder: (context, child) => BlocListener<AuthCubit, AuthState>(
            // Signing out (or an expired session) closes any open form,
            // dialog, sheet or snackbar: nothing of the old session stays.
            listenWhen: (previous, current) =>
                previous is AuthSuccess && current is! AuthSuccess,
            listener: (_, _) {
              _messengerKey.currentState?.clearSnackBars();
              _navigatorKey.currentState?.popUntil((route) => route.isFirst);
            },
            child: GestureDetector(
              // Tapping outside a text field closes the keyboard, on every page.
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: CorextraDevToolsOverlay(
                enabled: AppConfig.isDevToolsEnabled,
                child: child!,
              ),
            ),
          ),
          navigatorKey: _navigatorKey,
          scaffoldMessengerKey: _messengerKey,
          home: const _AuthGate(),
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

/// Shows the screen for the sign-in state; nothing else decides it.
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;

    return FadeSlideTransition(
      duration: context.motion(kDurationMedium),
      child: switch (state) {
        AuthInitial() ||
        AuthAutoLoginFailure() => const SplashPage(key: ValueKey('splash')),
        AuthLoggedOut() ||
        AuthLoading() ||
        AuthFailure() => const LoginPage(key: ValueKey('login')),
        AuthSuccess() => const HomePage(key: ValueKey('home')),
      },
    );
  }
}
