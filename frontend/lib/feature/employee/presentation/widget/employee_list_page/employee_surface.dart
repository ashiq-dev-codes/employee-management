import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:material_ui/material_ui.dart';

/// The rounded, tappable surface behind one employee, with hover and press
/// feedback. Highlighted: green tint, green border and a green bar on the leading edge.
class EmployeeSurface extends StatelessWidget {
  const EmployeeSurface({
    super.key,
    required this.isHighlighted,
    required this.semanticsLabel,
    required this.onTap,
    required this.child,
  });

  final bool isHighlighted;
  final String semanticsLabel;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlight = HighlightColors.of(context);
    final radius = BorderRadius.circular(kRadiusLarge);

    return Semantics(
      container: true,
      button: true,
      label: semanticsLabel,
      onTap: onTap,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: context.motion(kDurationMedium),
          decoration: BoxDecoration(
            color: isHighlighted ? highlight.tint : colors.surfaceContainerLow,
            borderRadius: radius,
            border: Border.all(
              color: isHighlighted ? highlight.accent : colors.outlineVariant,
            ),
          ),
          child: Stack(
            children: [
              child,
              PositionedDirectional(
                start: 0,
                top: 14,
                bottom: 14,
                child: AnimatedContainer(
                  duration: context.motion(kDurationMedium),
                  width: isHighlighted ? 4 : 0,
                  decoration: BoxDecoration(
                    color: highlight.accent,
                    borderRadius: const BorderRadiusDirectional.horizontal(
                      end: Radius.circular(4),
                    ),
                  ),
                ),
              ),
              // On top of the content so the whole surface reacts, even when a grid row stretches it.
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(onTap: onTap, borderRadius: radius),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
