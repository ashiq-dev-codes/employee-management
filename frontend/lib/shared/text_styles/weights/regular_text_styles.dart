import 'package:employee_management/shared/text_styles/base/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Text at FontWeight.w400.
class RegularTextStyles extends AppTextStyles {
  const RegularTextStyles();

  @override
  TextStyle textStyle({Color? color, double? size}) {
    return TextStyle(fontSize: size, fontWeight: FontWeight.w400, color: color);
  }
}
