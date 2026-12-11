import 'package:material_ui/material_ui.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// The list's pull-down header (a `CustomHeader`, as zero_40's
/// `AppSmartRefreshHeader`): a spinner that grows in as you pull and spins
/// while the list refreshes. The package's own Material headers look up
/// Flutter's localizations, which `material_ui`'s `MaterialApp` doesn't give.
class EmployeeListHeader extends StatelessWidget {
  const EmployeeListHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return CustomHeader(
      height: 64,
      builder: (context, mode) {
        final refreshing = mode == RefreshStatus.refreshing;
        final shown = refreshing || mode == RefreshStatus.canRefresh;

        return Center(
          child: AnimatedScale(
            scale: shown ? 1 : 0.6,
            duration: const Duration(milliseconds: 150),
            child: Semantics(
              label: refreshing ? 'Refreshing employees' : null,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: colors.primary,
                    // Fills as you pull, spins once released.
                    value: refreshing ? null : (shown ? 1 : 0.4),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
