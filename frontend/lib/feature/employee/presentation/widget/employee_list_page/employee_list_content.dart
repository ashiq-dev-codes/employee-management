import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_card.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/filter_bar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/page_header.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/summary_header.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/animation/staggered_entrance.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:employee_management/shared/widgets/ui_states/empty_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded page: header, counts, filters and the employee grid, with pull to refresh.
class EmployeeListContent extends StatelessWidget {
  const EmployeeListContent({super.key, required this.list});

  final EmployeeListSuccess list;

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<EmployeeFilterCubit>().state;
    final visible = filter.apply(list.employees);

    return LayoutBuilder(
      builder: (context, constraints) {
        final (:gutter, :columns) = contentLayout(constraints.maxWidth);
        final rows = (visible.length / columns).ceil();

        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, 24, gutter, kGap),
                sliver: SliverList.list(
                  children: [
                    const PageHeader(),
                    kHeight24,
                    SummaryHeader(state: list),
                    kHeight24,
                    FilterBar(list: list, filter: filter),
                  ],
                ),
              ),
              if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyResults(isFiltering: filter.isFiltering),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(gutter, 0, gutter, 16),
                  // Built lazily: only the rows on screen exist.
                  sliver: SliverList.builder(
                    itemCount: rows,
                    itemBuilder: (context, row) => AdaptiveRow(
                      columns: columns,
                      children: [
                        for (
                          var i = row * columns;
                          i < (row + 1) * columns && i < visible.length;
                          i++
                        )
                          StaggeredEntrance(
                            key: ValueKey(visible[i].id),
                            index: i,
                            child: EmployeeCard(employee: visible[i]),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _refresh(BuildContext context) async {
    // Read before the await: the context may be gone when the call returns.
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<EmployeeListCubit>().refresh();
    if (error != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorHandler.getErrorMessage(error))),
      );
    }
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.isFiltering});

  final bool isFiltering;

  @override
  Widget build(BuildContext context) {
    if (!isFiltering) {
      return const EmptyStateWidget(
        icon: LucideIcons.inbox,
        title: 'No employees yet',
        subtitle: 'Employees added in the backend will show up here. Pull down to refresh.',
      );
    }
    return EmptyStateWidget(
      icon: LucideIcons.searchX,
      title: 'No matches',
      subtitle: 'No employee matches this filter or search.',
      action: OutlinedButton.icon(
        onPressed: context.read<EmployeeFilterCubit>().clear,
        icon: const Icon(LucideIcons.x, size: 18),
        label: const Text('Clear filters'),
      ),
    );
  }
}
