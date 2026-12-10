import 'dart:math' as math;

import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/widgets/animation/staggered_entrance.dart';
import 'package:employee_management/shared/widgets/brand/brand_mark.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The login page's left half on wide screens: what the app is for.
class LoginBrandPanel extends StatelessWidget {
  const LoginBrandPanel({super.key});

  static const _benefits = [
    (LucideIcons.layoutDashboard, 'See your whole team at a glance'),
    (LucideIcons.userPlus, 'Add, edit and deactivate employees'),
    (LucideIcons.award, 'Long service highlighted in green'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final onBrand = colors.onPrimary;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary, colors.tertiary],
        ),
      ),
      child: SafeArea(
        // Fills the height when it fits; scrolls at large text sizes instead
        // of overflowing.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(48),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(0, constraints.maxHeight - 96),
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: onBrand.withValues(alpha: 0.4),
                            ),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const BrandMark(size: 44),
                        ),
                        Flexible(
                          child: Text(
                            'Employee Management',
                            style: AppText.semiBold.textStyle(
                              size: AppFontSize.s16,
                              color: onBrand,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      'Manage your team',
                      style: AppText.bold.textStyle(
                        size: AppFontSize.s32,
                        color: onBrand,
                      ),
                    ),
                    kHeight12,
                    Text(
                      'Everything about your people, in one calm place.',
                      style: AppText.regular.textStyle(
                        size: AppFontSize.s16,
                        color: onBrand.withValues(alpha: 0.85),
                      ),
                    ),
                    kHeight32,
                    for (final (index, (icon, text)) in _benefits.indexed)
                      StaggeredEntrance(
                        index: index,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            spacing: 12,
                            children: [
                              Icon(icon, size: 20, color: onBrand),
                              Flexible(
                                child: Text(
                                  text,
                                  style: AppText.medium.textStyle(
                                    size: AppFontSize.s14,
                                    color: onBrand,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const Spacer(),
                    Text(
                      'Admins only',
                      style: AppText.regular.textStyle(
                        size: AppFontSize.s13,
                        color: onBrand.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
