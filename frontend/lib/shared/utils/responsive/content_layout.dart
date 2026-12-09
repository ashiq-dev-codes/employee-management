import 'dart:math' as math;

import 'package:corextra/corextra.dart';
import 'package:employee_management/shared/constant/constants.dart';

/// Side gutters and column count for a screen width: 1 column on phones,
/// 2 on tablets, 3 on wide screens, content capped at [kMaxContentWidth] and centred.
({double gutter, int columns}) contentLayout(double width) {
  return (
    gutter: math.max(kGap, (width - kMaxContentWidth) / 2),
    columns: ResponsiveBreakpoints.valueOf(width, base: 1, lg: 2, xl: 3),
  );
}
