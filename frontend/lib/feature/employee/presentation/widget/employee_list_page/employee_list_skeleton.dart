import 'package:corextra/corextra.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/loading/skeleton.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded page's layout in shimmering grey shapes while the first load runs.
class EmployeeListSkeleton extends StatelessWidget {
  const EmployeeListSkeleton({super.key});

  static const _rows = 6;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading employees',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final (:gutter, :columns) = contentLayout(constraints.maxWidth);
          final asTable = constraints.xl;
          final perRow = asTable ? 1 : columns;

          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(gutter, 8, gutter, kGap),
            child: SkeletonShimmer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AdaptiveRow(
                    columns: 3,
                    children: [
                      SkeletonBox(height: 136, radius: kRadiusLarge),
                      SkeletonBox(height: 136, radius: kRadiusLarge),
                      SkeletonBox(height: 136, radius: kRadiusLarge),
                    ],
                  ),
                  const SkeletonBox(height: 48, radius: kRadius),
                  kHeight24,
                  const SkeletonBox(height: 16, width: 180, radius: 8),
                  kHeight16,
                  for (var row = 0; row < (_rows / perRow).ceil(); row++)
                    AdaptiveRow(
                      columns: perRow,
                      children: [
                        for (var i = 0; i < perRow; i++)
                          SkeletonBox(
                            height: asTable ? 68 : 104,
                            radius: kRadiusLarge,
                          ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
