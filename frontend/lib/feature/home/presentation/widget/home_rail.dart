import 'package:employee_management/feature/home/presentation/widget/account_menu.dart';
import 'package:employee_management/feature/home/presentation/widget/home_destination.dart';
import 'package:employee_management/feature/theme/presentation/widget/theme_menu.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/widgets/brand/brand_mark.dart';
import 'package:material_ui/material_ui.dart';

/// Side navigation for tablets and desktops: an icon rail, or a sidebar with
/// labels when [extended]. Brand on top; Theme and the account at the foot.
class HomeRail extends StatelessWidget {
  const HomeRail({
    super.key,
    required this.extended,
    required this.selected,
    required this.onSelected,
  });

  final bool extended;
  final HomeDestination selected;
  final ValueChanged<HomeDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: BorderDirectional(
          end: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: NavigationRail(
        backgroundColor: Colors.transparent,
        extended: extended,
        minExtendedWidth: 248,
        labelType: extended
            ? NavigationRailLabelType.none
            : NavigationRailLabelType.all,
        selectedIndex: selected.index,
        onDestinationSelected: (i) => onSelected(HomeDestination.values[i]),
        leading: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 20),
          child: extended
              ? SizedBox(
                  width: 216,
                  child: Row(
                    spacing: 12,
                    children: [
                      const BrandMark(),
                      Expanded(
                        child: Text(
                          'Employee Management',
                          style: AppText.bold.textStyle(size: AppFontSize.s16),
                        ),
                      ),
                    ],
                  ),
                )
              : const BrandMark(),
        ),
        destinations: [
          for (final destination in HomeDestination.values)
            NavigationRailDestination(
              icon: Icon(destination.icon),
              label: Text(destination.label),
            ),
        ],
        trailingAtBottom: true,
        trailing: Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ThemeMenu(),
              kHeight8,
              AccountMenu(showDetails: extended),
            ],
          ),
        ),
      ),
    );
  }
}
