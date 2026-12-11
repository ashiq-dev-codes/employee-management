import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_actions.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_details.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_footer.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_header.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_list_skeleton.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_header.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_row.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_tile.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/filter_bar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_employees.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/results_bar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/summary_header.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/animation/staggered_entrance.dart';
import 'package:employee_management/shared/widgets/loading/skeleton.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:employee_management/shared/widgets/ui_states/empty_state_widget.dart';
import 'package:employee_management/shared/widgets/ui_states/error_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

/// The Employees page body: stat cards, a pinned search-and-filter toolbar,
/// then the list area, which alone changes with the request: skeleton, error,
/// empty, or the employees (a table on wide screens, tiles on smaller ones).
/// A `SmartRefresher` (as in zero_40) adds pull down to refresh and pull up
/// to load the next page.
class EmployeeListContent extends StatefulWidget {
  const EmployeeListContent({super.key});

  @override
  State<EmployeeListContent> createState() => _EmployeeListContentState();
}

class _EmployeeListContentState extends State<EmployeeListContent> {
  final _refresher = RefreshController();

  @override
  void dispose() {
    _refresher.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await refreshEmployees(context);
    _refresher.refreshCompleted();
  }

  Future<void> _onLoading() async {
    final cubit = context.read<EmployeeListCubit>();
    final error = await cubit.loadMore();
    final state = cubit.state;
    if (error != null) {
      _refresher.loadFailed();
    } else if (state is EmployeeListSuccess && state.hasMore) {
      _refresher.loadComplete();
    } else {
      _refresher.loadNoData();
    }
  }

  // A new page 1 (another search, filter or sort, a refresh, an add) can have
  // more pages again, or none at all.
  void _syncFooter(EmployeeListState state) {
    if (state is! EmployeeListSuccess || state.page != 1) return;
    if (state.hasMore) {
      _refresher.resetNoData();
    } else {
      _refresher.loadNoData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EmployeeListCubit>().state;
    final summary = context.select(
      (EmployeeSummaryCubit cubit) => cubit.summary,
    );
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    // Phones get a floating Add button (see EmployeeListPage): keep room for it.
    final fabSpace = MediaQuery.sizeOf(context).width < 600 ? 80.0 : 0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final (:gutter, :columns) = contentLayout(constraints.maxWidth);
        final asTable = constraints.xl;
        final sides = EdgeInsets.symmetric(horizontal: gutter);

        return BlocListener<EmployeeListCubit, EmployeeListState>(
          listener: (_, state) => _syncFooter(state),
          child: SmartRefresher(
            controller: _refresher,
            onRefresh: _onRefresh,
            onLoading: _onLoading,
            // No footer at all when everyone fits on one page.
            enablePullUp: state is EmployeeListSuccess && state.lastPage > 1,
            header: const EmployeeListHeader(),
            footer: EmployeeListFooter(
              onRetry: _refresher.requestLoading,
              showEnd: state is EmployeeListSuccess && state.lastPage > 1,
              bottomSpace: fabSpace + bottomInset,
            ),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 0),
                  sliver: SliverToBoxAdapter(
                    child: _SummarySection(summary: summary),
                  ),
                ),
                PinnedHeaderSliver(
                  child: _Toolbar(
                    child: FilterBar(
                      query: state.query,
                      summary: summary,
                      gutter: gutter,
                    ),
                  ),
                ),
                ...switch (state) {
                  EmployeeListInitial() || EmployeeListLoading() => [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(gutter, kGap, gutter, kGap),
                      sliver: SliverToBoxAdapter(
                        child: EmployeeListSkeleton(
                          asTable: asTable,
                          columns: columns,
                        ),
                      ),
                    ),
                  ],
                  EmployeeListFailure(:final error) => [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorStateWidget(
                        title: "Couldn't load employees",
                        error: error,
                        onRetry: context.read<EmployeeListCubit>().getEmployees,
                      ),
                    ),
                  ],
                  EmployeeListSuccess(:final employees)
                      when employees.isEmpty =>
                    [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyResults(query: state.query),
                      ),
                    ],
                  EmployeeListSuccess(
                    :final employees,
                    :final total,
                    :final lastPage,
                  ) =>
                    [
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(gutter, kGap, gutter, 12),
                        sliver: SliverToBoxAdapter(
                          child: ResultsBar(
                            shown: employees.length,
                            total: total,
                          ),
                        ),
                      ),
                      SliverPadding(
                        // The footer keeps the room below when there is one.
                        padding: sides.copyWith(
                          bottom: lastPage > 1
                              ? 0
                              : 16 + fabSpace + bottomInset,
                        ),
                        sliver: asTable
                            ? _EmployeeTable(employees: employees)
                            : _EmployeeTiles(
                                employees: employees,
                                columns: columns,
                              ),
                      ),
                    ],
                },
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The stat cards once the summary is in, grey cards while it loads; nothing
/// if it failed (the list still works, and the Dashboard offers Retry).
class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.summary});

  final EmployeeSummaryModel? summary;

  @override
  Widget build(BuildContext context) {
    final failed = context.select(
      (EmployeeSummaryCubit cubit) => cubit.state is EmployeeSummaryFailure,
    );
    if (failed) return const SizedBox.shrink();

    return AnimatedSwitcher(
      duration: context.motion(kDurationMedium),
      child: switch (summary) {
        final summary? => SummaryHeader(summary: summary),
        null => const SkeletonShimmer(
          child: AdaptiveRow(
            columns: 3,
            children: [
              SkeletonBox(height: 136, radius: kRadiusLarge),
              SkeletonBox(height: 136, radius: kRadiusLarge),
              SkeletonBox(height: 136, radius: kRadiusLarge),
            ],
          ),
        ),
      },
    );
  }
}

/// The pinned band behind the search and chips, opaque so rows scroll under it.
class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: child,
      ),
    );
  }
}

/// Wide screens: column titles, then one row per employee, built lazily.
class _EmployeeTable extends StatelessWidget {
  const _EmployeeTable({required this.employees});

  final List<EmployeeModel> employees;

  @override
  Widget build(BuildContext context) {
    return SliverList.builder(
      itemCount: employees.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: EmployeeTableHeader(),
          );
        }
        final employee = employees[index - 1];
        return Padding(
          key: ValueKey(employee.id),
          padding: const EdgeInsets.only(bottom: 8),
          child: StaggeredEntrance(
            index: (index - 1) % EmployeeListCubit.perPage,
            child: EmployeeTableRow(
              employee: employee,
              onTap: () => showEmployeeDetails(context, employee),
            ),
          ),
        );
      },
    );
  }
}

/// Phones and tablets: tiles in [columns] columns, a row of tiles at a time.
class _EmployeeTiles extends StatelessWidget {
  const _EmployeeTiles({required this.employees, required this.columns});

  final List<EmployeeModel> employees;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = (employees.length / columns).ceil();

    return SliverList.builder(
      itemCount: rows,
      itemBuilder: (context, row) {
        return AdaptiveRow(
          columns: columns,
          children: [
            for (
              var i = row * columns;
              i < (row + 1) * columns && i < employees.length;
              i++
            )
              StaggeredEntrance(
                key: ValueKey(employees[i].id),
                // Each new page staggers from its own first row.
                index: i % EmployeeListCubit.perPage,
                child: EmployeeTile(
                  employee: employees[i],
                  onTap: () => showEmployeeDetails(context, employees[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.query});

  final EmployeeQueryParam query;

  @override
  Widget build(BuildContext context) {
    if (!query.isFiltering) {
      return EmptyStateWidget(
        icon: LucideIcons.usersRound,
        title: 'No employees yet',
        subtitle: 'Add your first employee to get started.',
        action: FilledButton.icon(
          onPressed: () => addEmployee(context),
          icon: const Icon(LucideIcons.userPlus, size: 18),
          label: const Text('Add employee'),
        ),
      );
    }
    return EmptyStateWidget(
      icon: LucideIcons.searchX,
      title: 'No matches',
      subtitle: _noMatchesText(),
      action: OutlinedButton.icon(
        onPressed: context.read<EmployeeListCubit>().clear,
        icon: const Icon(LucideIcons.x, size: 18),
        label: const Text('Clear filters'),
      ),
    );
  }

  // Names what is hiding everyone, so the way out is obvious.
  String _noMatchesText() {
    final chip = query.filter == EmployeeFilter.all
        ? ''
        : ' in ${query.filter.label}';
    return query.search.isEmpty
        ? 'No employees in ${query.filter.label}.'
        : 'Nothing matches "${query.search}"$chip.';
  }
}
