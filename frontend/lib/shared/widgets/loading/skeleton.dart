import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:material_ui/material_ui.dart';

/// A light band that sweeps across everything under it, the "shimmer" of a
/// loading screen. Wrap a whole loading layout once, so every shape shimmers
/// in step. Still when the OS asks to reduce motion.
class SkeletonShimmer extends StatefulWidget {
  const SkeletonShimmer({super.key, required this.child});

  final Widget child;

  @override
  State<SkeletonShimmer> createState() => _SkeletonShimmerState();
}

class _SkeletonShimmerState extends State<SkeletonShimmer>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return widget.child;

    final theme = Theme.of(context);
    final base = theme.colorScheme.surfaceContainerHighest;
    // The band is lighter than the shapes in both modes.
    final band = theme.brightness == Brightness.light
        ? theme.colorScheme.surfaceContainerLowest
        : theme.colorScheme.surfaceBright;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        // srcATop paints the gradient only where the shapes are.
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, band, base],
          stops: const [0.35, 0.5, 0.65],
          begin: const Alignment(-1, -0.3),
          end: const Alignment(1, 0.3),
          transform: _Slide((_controller.value * 2 - 1) * (rtl ? -1 : 1)),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

/// Moves the gradient sideways by [fraction] of the area's width (-1 to 1).
class _Slide extends GradientTransform {
  const _Slide(this.fraction);

  final double fraction;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * fraction, 0, 0);
}

/// A grey placeholder shape where content will appear.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius});

  final double? width;
  final double height;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius ?? kRadius / 2),
      ),
    );
  }
}
