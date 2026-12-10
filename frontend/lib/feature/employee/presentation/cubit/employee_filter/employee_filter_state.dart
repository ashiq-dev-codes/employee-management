part of 'employee_filter_cubit.dart';

/// The chosen filter chip, the search text and the sort order.
final class EmployeeFilterState with CorextraDataClass {
  const EmployeeFilterState({
    this.filter = EmployeeFilter.all,
    this.query = '',
    this.sort = EmployeeSort.name,
  });

  final EmployeeFilter filter;
  final String query;
  final EmployeeSort sort;

  /// Whether anything hides employees (the sort only reorders them).
  bool get isFiltering =>
      filter != EmployeeFilter.all || query.trim().isNotEmpty;

  /// The employees this filter and search leave on screen, in [sort] order.
  List<EmployeeModel> apply(List<EmployeeModel> employees) {
    final needle = query.trim().toLowerCase();
    return employees
        .where(filter.matches)
        .where((e) => needle.isEmpty || _searchText(e).contains(needle))
        .toList()
      ..sort(sort.compare);
  }

  EmployeeFilterState copyWith({
    EmployeeFilter? filter,
    String? query,
    EmployeeSort? sort,
  }) {
    return EmployeeFilterState(
      filter: filter ?? this.filter,
      query: query ?? this.query,
      sort: sort ?? this.sort,
    );
  }

  static String _searchText(EmployeeModel e) =>
      '${e.name ?? ''} ${e.designation ?? ''} ${e.department ?? ''}'
          .toLowerCase();

  @override
  Map<String, Object?> get fields => {
    'filter': filter,
    'query': query,
    'sort': sort,
  };
}
