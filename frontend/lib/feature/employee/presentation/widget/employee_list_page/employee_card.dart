import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_avatar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/highlight_badge.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/status_chip.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One employee. Long-service employees get a green tint, a green border and a badge.
class EmployeeCard extends StatelessWidget {
  const EmployeeCard({super.key, required this.employee});

  final EmployeeModel employee;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highlight = HighlightColors.of(context);
    final isHighlighted = employee.isHighlighted;
    final muted = colors.onSurfaceVariant;

    return Semantics(
      container: true,
      label: _semanticsLabel,
      child: ExcludeSemantics(
        child: AnimatedContainer(
          duration: context.motion(kDurationMedium),
          padding: const EdgeInsets.all(kGap),
          decoration: BoxDecoration(
            color: isHighlighted ? highlight.tint : colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(kRadiusLarge),
            border: Border.all(
              color: isHighlighted ? highlight.accent : colors.outlineVariant,
              width: isHighlighted ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EmployeeAvatar(employee: employee),
                  kWidth12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          employee.name ?? '-',
                          style: AppText.semiBold.textStyle(
                            size: AppFontSize.s16,
                          ),
                        ),
                        kHeight4,
                        Text(
                          employee.designation ?? '-',
                          style: AppText.regular.textStyle(
                            size: AppFontSize.s14,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isHighlighted) ...[kWidth8, const HighlightBadge()],
                ],
              ),
              kHeight16,
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (employee.department case final department?)
                    _Info(icon: LucideIcons.building2, text: department),
                  if (_joinedText case final joined?)
                    _Info(icon: LucideIcons.calendar, text: joined),
                  _Info(icon: LucideIcons.clock, text: _yearsText),
                ],
              ),
              // Pushes the footer down when a taller neighbour in the row stretches this card.
              const Spacer(),
              kHeight16,
              Row(
                children: [
                  StatusChip(isActive: employee.isActive),
                  const Spacer(),
                  Text(
                    employee.employeeCode ?? '',
                    style: AppText.medium.textStyle(
                      size: AppFontSize.s12,
                      color: muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? get _joinedText {
    final date = employee.joiningDate;
    if (date == null) return null;
    final text = date.formatDate(outputFormat: 'd MMM yyyy');
    return date.isAfter(DateTime.now()) ? 'Starts $text' : 'Joined $text';
  }

  String get _yearsText => switch (employee.yearsOfService) {
    1 => '1 year',
    final years => '$years years',
  };

  String get _semanticsLabel => [
    employee.name ?? '',
    '${employee.designation ?? ''}, ${employee.department ?? ''}',
    ?_joinedText,
    '$_yearsText of service',
    employee.isActive ? 'Active' : 'Inactive',
    if (employee.isHighlighted) 'Long-service highlight',
  ].join('. ');
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Icon(icon, size: 16, color: color),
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
