import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Search by name, designation or department, and filter chips with counts.
/// Side by side on wide screens, stacked on phones.
class FilterBar extends StatefulWidget {
  const FilterBar({super.key, required this.list, required this.filter});

  final EmployeeListSuccess list;
  final EmployeeFilterState filter;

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

    final chips = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in EmployeeFilter.values)
          ChoiceChip(
            label: Text('${filter.label}  ${widget.list.countFor(filter)}'),
            avatar: filter == EmployeeFilter.longService
                ? const Icon(LucideIcons.award, size: 16)
                : null,
            selected: widget.filter.filter == filter,
            onSelected: (_) => cubit.setFilter(filter),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) => constraints.xl
          ? Row(
              spacing: kGap,
              children: [
                Expanded(child: search),
                chips,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [search, chips],
            ),
    );
  }
}
