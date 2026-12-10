import 'dart:async';

import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_actions.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_avatar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/highlight_badge.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/status_chip.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Opens [EmployeeDetails]: a bottom sheet on phones, a dialog from tablets
/// up. Edit and Delete close it first, then run on the page's [context],
/// which holds the employee list.
Future<void> showEmployeeDetails(BuildContext context, EmployeeModel employee) {
  final isWide = ResponsiveBreakpoints.valueOf(
    MediaQuery.sizeOf(context).width,
    base: false,
    lg: true,
  );
  Widget details(BuildContext sheetContext) => EmployeeDetails(
    employee: employee,
    showClose: isWide,
    onEdit: () {
      Navigator.of(sheetContext).pop();
      editEmployee(context, employee);
    },
    onDelete: () {
      Navigator.of(sheetContext).pop();
      deleteEmployee(context, employee);
    },
  );
  if (isWide) {
    return showDialog<void>(
      context: context,
      builder: (sheetContext) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: details(sheetContext),
        ),
      ),
    );
  }
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: details,
  );
}

/// Everything about one employee, from the already loaded list (no extra request).
class EmployeeDetails extends StatelessWidget {
  const EmployeeDetails({
    super.key,
    required this.employee,
    this.showClose = false,
    this.onEdit,
    this.onDelete,
  });

  final EmployeeModel employee;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// A close button for the dialog; the bottom sheet has its drag handle.
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, showClose ? 24 : 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              EmployeeAvatar(employee: employee, radius: 30),
              kWidth16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        employee.displayName,
                        style: AppText.bold.textStyle(size: AppFontSize.s20),
                      ),
                    ),
                    if (employee.designation case final designation?)
                      Text(
                        designation,
                        style: AppText.regular.textStyle(
                          size: AppFontSize.s14,
                          color: muted,
                        ),
                      ),
                    kHeight8,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip(isActive: employee.isActive),
                        if (employee.isHighlighted) const HighlightBadge(),
                      ],
                    ),
                  ],
                ),
              ),
              if (showClose)
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(LucideIcons.x),
                  onPressed: () => Navigator.of(context).pop(),
                ),
            ],
          ),
          if (employee.isHighlighted) ...[kHeight20, const _HighlightNote()],
          kHeight20,
          _DetailGroup(
            children: [
              _DetailRow(
                icon: LucideIcons.hash,
                label: 'Employee ID',
                value: employee.employeeCode ?? '-',
              ),
              _DetailRow(
                icon: LucideIcons.mail,
                label: 'Email',
                value: employee.email ?? '-',
                trailing: employee.email == null
                    ? null
                    : _CopyButton(text: employee.email!),
              ),
              _DetailRow(
                icon: LucideIcons.building2,
                label: 'Department',
                value: employee.department ?? '-',
              ),
              _DetailRow(
                icon: LucideIcons.calendar,
                label: employee.hasNotStarted ? 'Starts' : 'Joined',
                value: employee.joiningDateText ?? '-',
              ),
              _DetailRow(
                icon: LucideIcons.clock,
                label: 'Service',
                value: employee.serviceLabel,
              ),
            ],
          ),
          if (onEdit != null || onDelete != null) ...[
            kHeight20,
            Row(
              spacing: 12,
              children: [
                if (onDelete != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onDelete,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      icon: const Icon(LucideIcons.trash2, size: 18),
                      label: const Text('Delete'),
                    ),
                  ),
                if (onEdit != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(LucideIcons.pencil, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HighlightNote extends StatelessWidget {
  const _HighlightNote();

  @override
  Widget build(BuildContext context) {
    final highlight = HighlightColors.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlight.tint,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: highlight.accent),
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(LucideIcons.award, size: 20, color: highlight.accent),
          Expanded(
            child: Text(
              'Active with more than 5 years of service, so this employee is highlighted.',
              style: AppText.medium.textStyle(size: AppFontSize.s14),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailGroup extends StatelessWidget {
  const _DetailGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(kRadiusLarge),
      ),
      child: Column(
        children: [
          for (final (index, child) in children.indexed) ...[
            if (index > 0) const Divider(indent: 48),
            child,
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 8, 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: muted),
          kWidth16,
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppText.regular.textStyle(
                      size: AppFontSize.s12,
                      color: muted,
                    ),
                  ),
                  Text(
                    value,
                    style: AppText.medium.textStyle(size: AppFontSize.s14),
                  ),
                ],
              ),
            ),
          ),
          // Keeps every row as tall as the one with the copy button.
          trailing ?? const SizedBox(height: 48),
        ],
      ),
    );
  }
}

/// Copies [text]; the icon turns into a tick for a moment as confirmation.
class _CopyButton extends StatefulWidget {
  const _CopyButton({required this.text});

  final String text;

  @override
  State<_CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<_CopyButton> {
  Timer? _reset;
  bool _copied = false;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final highlight = HighlightColors.of(context);

    return IconButton(
      tooltip: _copied ? 'Copied' : 'Copy email',
      onPressed: _copy,
      icon: AnimatedSwitcher(
        duration: kDurationFast,
        child: _copied
            ? Icon(
                LucideIcons.check,
                key: const ValueKey('copied'),
                size: 18,
                color: highlight.accent,
              )
            : const Icon(LucideIcons.copy, key: ValueKey('copy'), size: 18),
      ),
    );
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }
}
