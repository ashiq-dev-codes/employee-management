import 'dart:math' as math;

import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_button.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/sort_menu.dart';
import 'package:employee_management/feature/theme/presentation/widget/theme_menu.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The page's top bar: brand mark and title, then sort, refresh and theme, lined up
/// with the content's gutters so it stays aligned on wide screens.
class EmployeeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const EmployeeAppBar({super.key});

  static const double _height = 64;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (:gutter, columns: _) = contentLayout(
      MediaQuery.sizeOf(context).width,
    );

    return AppBar(
      toolbarHeight: _height,
      titleSpacing: gutter,
      actionsPadding: EdgeInsetsDirectional.only(end: math.max(0, gutter - 8)),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          ExcludeSemantics(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                LucideIcons.usersRound,
                size: 20,
                color: colors.onPrimary,
              ),
            ),
          ),
          // Flexible lets the app bar's default ellipsis shorten the title at
          // very large text sizes instead of overflowing into the actions.
          Flexible(
            child: Semantics(
              header: true,
              child: Text(
                'Employees',
                style: AppText.bold.textStyle(size: AppFontSize.s20),
              ),
            ),
          ),
        ],
      ),
      actions: const [SortMenu(), RefreshButton(), ThemeMenu()],
    );
  }
}
