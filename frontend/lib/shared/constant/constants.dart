import 'package:material_ui/material_ui.dart';

// Spacing
const kHeight4 = SizedBox(height: 4);
const kHeight8 = SizedBox(height: 8);
const kHeight12 = SizedBox(height: 12);
const kHeight16 = SizedBox(height: 16);
const kHeight20 = SizedBox(height: 20);
const kHeight24 = SizedBox(height: 24);
const kHeight32 = SizedBox(height: 32);
const kWidth4 = SizedBox(width: 4);
const kWidth8 = SizedBox(width: 8);
const kWidth12 = SizedBox(width: 12);
const kWidth16 = SizedBox(width: 16);

const double kGap = 16;
const kPagePadding = EdgeInsets.fromLTRB(kGap, 24, kGap, 32);

// Shapes
const double kRadius = 12;
const double kRadiusLarge = 16;
const double kRadiusSheet = 24;

// Layout: content stops growing here and is centred on wide screens.
const double kMaxContentWidth = 1200;

// Motion: short enough never to make the user wait.
const kDurationFast = Duration(milliseconds: 150);
const kDurationMedium = Duration(milliseconds: 250);
const kDurationSlow = Duration(milliseconds: 350);
const kStaggerStep = Duration(milliseconds: 40);

/// How long a busy spinner stays at least, so a fast answer is still seen.
const kMinBusy = Duration(milliseconds: 600);
