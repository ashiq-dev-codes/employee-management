import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app bar's theme menu: System, Light or Dark, with the current choice
/// ticked. Its icon shows the choice and spins into the new one on a change.
class ThemeMenu extends StatelessWidget {
  const ThemeMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<ThemeCubit>().state;

    return PopupMenuButton<ThemeMode>(
      tooltip: 'Theme: ${current._label}',
      initialValue: current,
      onSelected: context.read<ThemeCubit>().setMode,
      itemBuilder: (_) => [
        for (final mode in ThemeMode.values)
          CheckedPopupMenuItem(
            value: mode,
            checked: mode == current,
            child: Row(
              spacing: 12,
              children: [Icon(mode._icon, size: 18), Text(mode._label)],
            ),
          ),
      ],
      icon: AnimatedSwitcher(
        duration: context.motion(kDurationSlow),
        switchInCurve: Curves.easeOutBack,
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: 0.5, end: 1.0).animate(animation),
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: Icon(current._icon, key: ValueKey(current)),
      ),
    );
  }
}

extension on ThemeMode {
  String get _label => switch (this) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  IconData get _icon => switch (this) {
    ThemeMode.system => LucideIcons.monitor,
    ThemeMode.light => LucideIcons.sun,
    ThemeMode.dark => LucideIcons.moon,
  };
}
