import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app's logo: a people icon on a rounded gradient square.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primary, colors.tertiary],
          ),
          borderRadius: BorderRadius.circular(size * 0.28),
        ),
        child: Icon(
          LucideIcons.usersRound,
          size: size * 0.55,
          color: colors.onPrimary,
        ),
      ),
    );
  }
}
