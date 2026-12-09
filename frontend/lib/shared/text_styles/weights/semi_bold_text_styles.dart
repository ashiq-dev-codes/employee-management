import 'package:employee_management/shared/text_styles/base/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// Text at FontWeight.w600.
class SemiBoldTextStyles extends AppTextStyles {
  const SemiBoldTextStyles();

  @override
  TextStyle textStyle({Color? color, double? size}) {
    return TextStyle(fontSize: size, fontWeight: FontWeight.w600, color: color);
  }
}
