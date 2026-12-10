import 'package:material_ui/material_ui.dart';

/// Column widths (flex) and padding shared by the employee table's header and rows.
abstract final class EmployeeTableColumns {
  static const employee = 5;
  static const role = 4;
  static const joined = 3;
  static const service = 2;
  static const status = 2;

  /// Room for the row's ⋮ menu (a 48 dp tap target).
  static const double trailing = 48;

  static const padding = EdgeInsets.symmetric(horizontal: 20);
}
