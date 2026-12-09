import 'package:employee_management/shared/text_styles/weights/bold_text_styles.dart';
import 'package:employee_management/shared/text_styles/weights/medium_text_styles.dart';
import 'package:employee_management/shared/text_styles/weights/regular_text_styles.dart';
import 'package:employee_management/shared/text_styles/weights/semi_bold_text_styles.dart';

/// Every text style in the app: `AppText.semiBold.textStyle(size: AppFontSize.s16)`.
/// Leave out the colour to inherit the theme's text colour (light or dark).
class AppText {
  static const regular = RegularTextStyles();
  static const medium = MediumTextStyles();
  static const semiBold = SemiBoldTextStyles();
  static const bold = BoldTextStyles();
}
