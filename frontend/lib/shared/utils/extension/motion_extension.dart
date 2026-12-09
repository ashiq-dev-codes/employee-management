import 'package:material_ui/material_ui.dart';

/// Turns animations off when the OS asks to reduce motion.
extension Motion on BuildContext {
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);

  /// [duration], or zero when the user asked to reduce motion.
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}
