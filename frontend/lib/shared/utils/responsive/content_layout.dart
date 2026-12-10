import 'dart:math' as math;

import 'package:corextra/corextra.dart';
import 'package:employee_management/shared/constant/constants.dart';

/// Side gutters and tile columns for a width: 1 column on phones, 2 from
/// tablets up; content capped at [kMaxContentWidth] and centred.
({double gutter, int columns}) contentLayout(double width) {
  final minGutter = ResponsiveBreakpoints.valueOf(width, base: kGap, lg: 24.0);
  return (
    gutter: math.max(minGutter, (width - kMaxContentWidth) / 2),
    columns: ResponsiveBreakpoints.valueOf(width, base: 1, lg: 2),
  );
}
