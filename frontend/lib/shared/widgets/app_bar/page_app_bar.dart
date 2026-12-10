import 'dart:math' as math;

import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:material_ui/material_ui.dart';

/// A page's top bar: its title and actions, lined up with the content's
/// gutters so it stays aligned on wide screens.
class PageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PageAppBar({super.key, required this.title, this.actions = const []});

  static const double _height = 64;

  final String title;
  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    // Measured against this page's own width, which excludes the side navigation.
    return LayoutBuilder(
      builder: (context, constraints) {
        final (:gutter, columns: _) = contentLayout(constraints.maxWidth);

        return AppBar(
          toolbarHeight: _height,
          titleSpacing: gutter,
          actionsPadding: EdgeInsetsDirectional.only(
            end: math.max(0, gutter - 8),
          ),
          title: Semantics(
            header: true,
            child: Text(
              title,
              style: AppText.bold.textStyle(size: AppFontSize.s20),
            ),
          ),
          actions: actions,
        );
      },
    );
  }
}
