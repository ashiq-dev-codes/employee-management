import 'package:material_ui/material_ui.dart';

/// One font weight; [textStyle] builds a style at any size and colour.
abstract class AppTextStyles {
  const AppTextStyles();

  TextStyle textStyle({Color? color, double? size});
}
