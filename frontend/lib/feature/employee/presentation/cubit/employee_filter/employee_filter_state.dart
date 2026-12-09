part of 'employee_filter_cubit.dart';

/// The chosen filter chip and the search text.
final class EmployeeFilterState with CorextraDataClass {
  const EmployeeFilterState({
    this.filter = EmployeeFilter.all,
    this.query = '',
  });

  final EmployeeFilter filter;
  final String query;

  bool get isFiltering =>
      filter != EmployeeFilter.all || query.trim().isNotEmpty;

  /// The employees this filter and search leave on screen, in the same order.
  List<EmployeeModel> apply(List<EmployeeModel> employees) {
    final needle = query.trim().toLowerCase();
    return employees
        .where(filter.matches)
        .where((e) => needle.isEmpty || _searchText(e).contains(needle))
        .toList();
  }

  static String _searchText(EmployeeModel e) =>
      '${e.name ?? ''} ${e.designation ?? ''} ${e.department ?? ''}'
          .toLowerCase();

  @override
  Map<String, Object?> get fields => {'filter': filter, 'query': query};
}
