import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_actions.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_details.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_header.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_row.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_tile.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/filter_bar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/refresh_employees.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/results_bar.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/summary_header.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/responsive/content_layout.dart';
import 'package:employee_management/shared/widgets/animation/staggered_entrance.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:employee_management/shared/widgets/ui_states/empty_state_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The loaded page: stat cards, a pinned search-and-filter toolbar, and the
/// employees as a table on wide screens or tiles on smaller ones. Pull to refresh.
class EmployeeListContent extends StatelessWidget {
  const EmployeeListContent({super.key, required this.list});

  final EmployeeListSuccess list;

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<EmployeeFilterCubit>().state;
    final visible = filter.apply(list.employees);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final (:gutter, :columns) = contentLayout(constraints.maxWidth);

        return RefreshIndicator(
          onRefresh: () => refreshEmployees(context),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 0),
                sliver: SliverToBoxAdapter(child: SummaryHeader(state: list)),
              ),
              PinnedHeaderSliver(
                child: _Toolbar(
                  child: FilterBar(list: list, filter: filter, gutter: gutter),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(gutter, kGap, gutter, 12),
                sliver: SliverToBoxAdapter(
                  child: ResultsBar(
                    shown: visible.length,
                    total: list.employees.length,
                  ),
                ),
              ),
              if (visible.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyResults(filter: filter),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    0,
                    gutter,
                    96 + bottomInset,
                  ),
                  sliver: constraints.xl
                      ? _EmployeeTable(employees: visible)
                      : _EmployeeTiles(employees: visible, columns: columns),
                ),
            ],
          ),
        );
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
            index: index - 1,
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
    return SliverList.builder(
      itemCount: (employees.length / columns).ceil(),
      itemBuilder: (context, row) => AdaptiveRow(
        columns: columns,
        children: [
          for (
            var i = row * columns;
            i < (row + 1) * columns && i < employees.length;
            i++
          )
            StaggeredEntrance(
              key: ValueKey(employees[i].id),
              index: i,
              child: EmployeeTile(
                employee: employees[i],
                onTap: () => showEmployeeDetails(context, employees[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.filter});

  final EmployeeFilterState filter;

  @override
  Widget build(BuildContext context) {
    if (!filter.isFiltering) {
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
        onPressed: context.read<EmployeeFilterCubit>().clear,
        icon: const Icon(LucideIcons.x, size: 18),
        label: const Text('Clear filters'),
      ),
    );
  }

  // Names what is hiding everyone, so the way out is obvious.
  String _noMatchesText() {
    final query = filter.query.trim();
    final chip = filter.filter == EmployeeFilter.all
        ? ''
        : ' in ${filter.filter.label}';
    return query.isEmpty
        ? 'No employees in ${filter.filter.label}.'
        : 'Nothing matches "$query"$chip.';
  }
}
