import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_avatar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_surface.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_columns.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/highlight_badge.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/status_chip.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One employee as a table row on wide screens. Tap for the details.
class EmployeeTableRow extends StatelessWidget {
  const EmployeeTableRow({
    super.key,
    required this.employee,
    required this.onTap,
  });

  final EmployeeModel employee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final primary = AppText.medium.textStyle(size: AppFontSize.s14);
    final secondary = AppText.regular.textStyle(
      size: AppFontSize.s13,
      color: muted,
    );

    return EmployeeSurface(
      isHighlighted: employee.isHighlighted,
      semanticsLabel: employee.semanticsLabel,
      onTap: onTap,
      child: Padding(
        padding: EmployeeTableColumns.padding.copyWith(top: 14, bottom: 14),
        child: Row(
          children: [
            Expanded(
              flex: EmployeeTableColumns.employee,
              child: Row(
                children: [
                  EmployeeAvatar(employee: employee),
                  kWidth12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              employee.displayName,
                              style: AppText.semiBold.textStyle(
                                size: AppFontSize.s14,
                              ),
                            ),
                            if (employee.isHighlighted) const HighlightBadge(),
                          ],
                        ),
                        if (employee.email case final email?)
                          Text(email, style: secondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _Cell(
              flex: EmployeeTableColumns.role,
              children: [
                Text(employee.designation ?? '-', style: primary),
                if (employee.department case final department?)
                  Text(department, style: secondary),
              ],
            ),
            _Cell(
              flex: EmployeeTableColumns.joined,
              children: [
                Text(employee.joiningDateText ?? '-', style: primary),
                if (employee.hasNotStarted)
                  Text('Not started', style: secondary),
              ],
            ),
            _Cell(
              flex: EmployeeTableColumns.service,
              children: [Text(employee.serviceLabel, style: primary)],
            ),
            _Cell(
              flex: EmployeeTableColumns.status,
              children: [StatusChip(isActive: employee.isActive)],
            ),
            SizedBox(
              width: EmployeeTableColumns.trailing,
              child: Icon(LucideIcons.chevronRight, size: 18, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.flex, required this.children});

  final int flex;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: children,
        ),
      ),
    );
  }
}
