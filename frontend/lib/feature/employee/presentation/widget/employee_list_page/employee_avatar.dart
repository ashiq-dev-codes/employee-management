import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A circle with the employee's initials: green for long service, muted when inactive.
class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({super.key, required this.employee});

  final EmployeeModel employee;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlight = HighlightColors.of(context);
    final (background, foreground) = switch (employee) {
      EmployeeModel(isHighlighted: true) => (
        highlight.accent,
        highlight.onAccent,
      ),
      EmployeeModel(isActive: true) => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };

    return CircleAvatar(
      radius: 22,
      backgroundColor: background,
      child: Text(
        _initials,
        style: AppText.bold.textStyle(size: AppFontSize.s14, color: foreground),
      ),
    );
  }

  String get _initials => (employee.name ?? '')
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();
}
