import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_avatar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_details.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:material_ui/material_ui.dart';

/// A compact employee line for dashboard cards: avatar, name, designation and
/// a [trailing] note. Opens the details.
class DashboardEmployeeTile extends StatelessWidget {
  const DashboardEmployeeTile({
    super.key,
    required this.employee,
    required this.trailing,
  });

  final EmployeeModel employee;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 56,
      onTap: () => showEmployeeDetails(context, employee),
      leading: EmployeeAvatar(employee: employee),
      title: Text(
        employee.displayName,
        style: AppText.semiBold.textStyle(size: AppFontSize.s14),
      ),
      subtitle: employee.designation == null
          ? null
          : Text(
              employee.designation!,
              style: AppText.regular.textStyle(
                size: AppFontSize.s13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
      trailing: trailing,
    );
  }
}
