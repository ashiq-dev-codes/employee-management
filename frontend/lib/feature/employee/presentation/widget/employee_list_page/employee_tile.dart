import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_avatar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_surface.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/highlight_badge.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/status_chip.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One employee as a compact row, for phones and tablets. Tap for the details.
class EmployeeTile extends StatelessWidget {
  const EmployeeTile({super.key, required this.employee, required this.onTap});

  final EmployeeModel employee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return EmployeeSurface(
      isHighlighted: employee.isHighlighted,
      semanticsLabel: employee.semanticsLabel,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(kGap, 14, kGap, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EmployeeAvatar(employee: employee),
            kWidth12,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          employee.displayName,
                          style: AppText.semiBold.textStyle(
                            size: AppFontSize.s16,
                          ),
                        ),
                      ),
                      if (employee.isHighlighted) ...[
                        kWidth8,
                        const HighlightBadge(),
                      ],
                    ],
                  ),
                  kHeight4,
                  Text(
                    employee.roleLine,
                    style: AppText.regular.textStyle(
                      size: AppFontSize.s14,
                      color: muted,
                    ),
                  ),
                  kHeight12,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            if (employee.joinedLabel case final joined?)
                              _Meta(icon: LucideIcons.calendar, text: joined),
                            _Meta(
                              icon: LucideIcons.clock,
                              text: employee.serviceLabel,
                            ),
                          ],
                        ),
                      ),
                      kWidth8,
                      StatusChip(isActive: employee.isActive),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 15, color: color),
        Flexible(
          child: Text(
            text,
            style: AppText.regular.textStyle(
              size: AppFontSize.s13,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
