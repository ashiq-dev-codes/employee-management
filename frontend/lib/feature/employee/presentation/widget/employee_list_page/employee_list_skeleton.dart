import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/page_header.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/loading/skeleton.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:material_ui/material_ui.dart';

/// The page's layout in grey shapes while the first load runs.
class EmployeeListSkeleton extends StatelessWidget {
  const EmployeeListSkeleton({super.key});

  static const _cards = 6;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading employees',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final (:gutter, :columns) = contentLayout(constraints.maxWidth);

          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(gutter, 24, gutter, kGap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PageHeader(),
                kHeight24,
                SkeletonPulse(
                  child: Column(
                    children: [
                      const AdaptiveRow(
                        columns: 3,
                        children: [
                          SkeletonBox(height: 96, radius: kRadiusLarge),
                          SkeletonBox(height: 96, radius: kRadiusLarge),
                          SkeletonBox(height: 96, radius: kRadiusLarge),
                        ],
                      ),
                      kHeight8,
                      const SkeletonBox(height: 48, radius: kRadius),
                      kHeight24,
                      for (var row = 0; row < (_cards / columns).ceil(); row++)
                        AdaptiveRow(
                          columns: columns,
                          children: [
                            for (var i = 0; i < columns; i++)
                              const SkeletonBox(
                                height: 150,
                                radius: kRadiusLarge,
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
