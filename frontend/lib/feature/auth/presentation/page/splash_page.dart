import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/widgets/brand/brand_mark.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: starts the auto-login, shows the brand while it runs, or
/// why it failed with Retry. No artificial delay.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    context.read<AuthCubit>().autoLogin();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthCubit>().state;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const _Entrance(child: BrandMark(size: 72)),
                  kHeight20,
                  Text(
                    'Employee Management',
                    textAlign: TextAlign.center,
                    style: AppText.bold.textStyle(size: AppFontSize.s24),
                  ),
                  kHeight4,
                  Text(
                    'Your team, in one place',
                    textAlign: TextAlign.center,
                    style: AppText.regular.textStyle(
                      size: AppFontSize.s14,
                      color: muted,
                    ),
                  ),
                  kHeight32,
                  AnimatedSwitcher(
                    duration: context.motion(kDurationMedium),
                    child: switch (state) {
                      AuthAutoLoginFailure(:final error) => _CheckFailed(
                        error: error,
                      ),
                      _ => const _Checking(),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scales and fades the logo in once.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: context.motion(const Duration(milliseconds: 600)),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.scale(scale: 0.7 + 0.3 * t, child: child),
      ),
      child: child,
    );
  }
}

class _Checking extends StatelessWidget {
  const _Checking();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 160,
      child: LinearProgressIndicator(
        semanticsLabel: 'Checking your session',
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
    );
  }
}

class _CheckFailed extends StatelessWidget {
  const _CheckFailed({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(LucideIcons.wifiOff, color: colors.error),
        kHeight12,
        Text(
          ErrorHandler.getErrorMessage(error),
          textAlign: TextAlign.center,
          style: AppText.regular.textStyle(
            size: AppFontSize.s14,
            color: colors.onSurfaceVariant,
          ),
        ),
        kHeight16,
        FilledButton.icon(
          onPressed: context.read<AuthCubit>().autoLogin,
          icon: const Icon(LucideIcons.refreshCw, size: 18),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}
