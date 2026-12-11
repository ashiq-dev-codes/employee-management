import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/widgets/loading/skeleton.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:material_ui/material_ui.dart';

/// The list's rows in shimmering grey shapes while page 1 loads; the stat
/// cards and the search stay on screen above it.
class EmployeeListSkeleton extends StatelessWidget {
  const EmployeeListSkeleton({
    super.key,
    required this.asTable,
    required this.columns,
  });

  static const _rows = 6;

  final bool asTable;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final perRow = asTable ? 1 : columns;

    return Semantics(
      label: 'Loading employees',
      child: SkeletonShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
  }
}
