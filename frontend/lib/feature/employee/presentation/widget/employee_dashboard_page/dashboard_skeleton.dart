import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/loading/skeleton.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:material_ui/material_ui.dart';

/// The dashboard's layout in shimmering grey shapes while the list loads.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading dashboard',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final (:gutter, columns: _) = contentLayout(constraints.maxWidth);
          final perRow = constraints.maxWidth - 2 * gutter >= 640 ? 4 : 2;

          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(gutter, 16, gutter, kGap),
            child: SkeletonShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonBox(width: 260, height: 28, radius: 8),
                  kHeight8,
                  const SkeletonBox(width: 180, height: 16, radius: 8),
                  kHeight20,
                  for (var row = 0; row < 4 / perRow; row++)
                    AdaptiveRow(
                      columns: perRow,
                      children: [
                        for (var i = 0; i < perRow; i++)
                          const SkeletonBox(height: 120, radius: kRadiusLarge),
                      ],
                    ),
                  const SkeletonBox(height: 280, radius: kRadiusLarge),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
