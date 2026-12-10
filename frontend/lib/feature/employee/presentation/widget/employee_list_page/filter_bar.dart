import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Search by name, designation or department, and filter chips with counts.
/// Side by side on wide screens; on phones the chips scroll sideways, edge to edge, under the search.
class FilterBar extends StatefulWidget {
  const FilterBar({
    super.key,
    required this.list,
    required this.filter,
    required this.gutter,
  });

  final EmployeeListSuccess list;
  final EmployeeFilterState filter;

  /// The page's side margin; the bar pads itself so the chips can scroll under it.
  final double gutter;

  @override
  State<FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends State<FilterBar> {
  late final _controller = TextEditingController(text: widget.filter.query);

  @override
  void didUpdateWidget(FilterBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Clear filters" empties the query in the cubit; keep the field in step.
    if (widget.filter.query != _controller.text) {
      _controller.text = widget.filter.query;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<EmployeeFilterCubit>();

    final search = TextField(
      controller: _controller,
      onChanged: cubit.search,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search name, role or department',
        prefixIcon: const Icon(LucideIcons.search, size: 20),
        suffixIcon: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => _controller.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(LucideIcons.x, size: 18),
                  onPressed: () {
                    _controller.clear();
                    cubit.search('');
                  },
                ),
        ),
      ),
    );

    final chips = [
      for (final filter in EmployeeFilter.values)
        _FilterChip(
          filter: filter,
          count: widget.list.countFor(filter),
          selected: widget.filter.filter == filter,
          onSelected: () => cubit.setFilter(filter),
        ),
    ];

    final sides = EdgeInsets.symmetric(horizontal: widget.gutter);

    return LayoutBuilder(
      builder: (context, constraints) => constraints.xl
          ? Padding(
              padding: sides,
              child: Row(
                spacing: kGap,
                children: [
                  Expanded(child: search),
                  Row(spacing: 8, children: chips),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Padding(padding: sides, child: search),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: sides,
                  child: Row(spacing: 8, children: chips),
                ),
              ],
            ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.filter,
    required this.count,
    required this.selected,
    required this.onSelected,
  });

  final EmployeeFilter filter;
  final int count;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      label: '${filter.label}, $count',
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onSelected(),
        avatar: filter == EmployeeFilter.longService
            ? const Icon(LucideIcons.award, size: 16)
            : null,
        label: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Text(filter.label),
              AnimatedContainer(
                duration: kDurationFast,
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: selected
                      ? colors.onSecondaryContainer.withValues(alpha: 0.12)
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$count',
                  style: AppText.semiBold.textStyle(size: AppFontSize.s12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
