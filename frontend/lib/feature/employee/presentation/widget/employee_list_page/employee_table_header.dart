import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_columns.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:material_ui/material_ui.dart';

/// The column titles above the employee table on wide screens.
class EmployeeTableHeader extends StatelessWidget {
  const EmployeeTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    // Each row already reads out all of its values, so the titles would only repeat them.
    return ExcludeSemantics(
      child: Padding(
        padding: EmployeeTableColumns.padding,
        child: Row(
          children: [
            _Title('Employee', flex: EmployeeTableColumns.employee, indent: 0),
            _Title('Role', flex: EmployeeTableColumns.role),
            _Title('Joined', flex: EmployeeTableColumns.joined),
            _Title('Service', flex: EmployeeTableColumns.service),
            _Title('Status', flex: EmployeeTableColumns.status),
            const SizedBox(width: EmployeeTableColumns.trailing),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  // Matches the 12 px each row cell after the first starts with.
  const _Title(this.text, {required this.flex, this.indent = 12});

  final String text;
  final int flex;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: indent),
        child: Text(
          text.toUpperCase(),
          style: AppText.semiBold
              .textStyle(
                size: AppFontSize.s12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )
              .copyWith(letterSpacing: 0.8),
        ),
      ),
    );
  }
}
