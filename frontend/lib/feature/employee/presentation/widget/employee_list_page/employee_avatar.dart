import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A circle with the employee's initials: green for long service, muted when inactive.
class EmployeeAvatar extends StatelessWidget {
  const EmployeeAvatar({super.key, required this.employee, this.radius = 20});

  final EmployeeModel employee;
  final double radius;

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
      radius: radius,
      backgroundColor: background,
      child: Text(
        employee.initials,
        style: AppText.bold.textStyle(size: radius * 0.66, color: foreground),
      ),
    );
  }
}
