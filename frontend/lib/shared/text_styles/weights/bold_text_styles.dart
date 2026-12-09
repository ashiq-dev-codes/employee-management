import 'package:employee_management/shared/text_styles/base/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Text at FontWeight.w700.
class BoldTextStyles extends AppTextStyles {
  const BoldTextStyles();

  @override
  TextStyle textStyle({Color? color, double? size}) {
    return TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: color);
  }
}
