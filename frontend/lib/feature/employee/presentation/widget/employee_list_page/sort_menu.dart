import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The app bar's sort menu, with the current order ticked. Shows that order's name on wide screens.
class SortMenu extends StatelessWidget {
  const SortMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.select((EmployeeFilterCubit c) => c.state.sort);
    final showLabel = ResponsiveBreakpoints.valueOf(
      MediaQuery.sizeOf(context).width,
      base: false,
      lg: true,
    );

    return PopupMenuButton<EmployeeSort>(
      tooltip: 'Sort: ${current.label}',
      initialValue: current,
      onSelected: context.read<EmployeeFilterCubit>().setSort,
      itemBuilder: (_) => [
        for (final sort in EmployeeSort.values)
          CheckedPopupMenuItem(
            value: sort,
            checked: sort == current,
            child: Text(sort.label),
          ),
      ],
      icon: showLabel ? null : const Icon(LucideIcons.arrowUpDown),
      child: showLabel
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  const Icon(LucideIcons.arrowUpDown, size: 18),
                  Text(
                    current.label,
                    style: AppText.medium.textStyle(size: AppFontSize.s14),
                  ),
                ],
              ),
            )
          : null,
    );
  }
}
