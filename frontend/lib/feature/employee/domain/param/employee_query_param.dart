import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';

/// What the employee list asks the API for: search, filter chip and sort. The
/// page is the cubit's, so it's passed to [toJson].
class EmployeeQueryParam with CorextraDataClass {
  const EmployeeQueryParam({
    this.search = '',
    this.filter = EmployeeFilter.all,
    this.sort = EmployeeSort.name,
  });

  /// Trimmed: "asha " asks for the same as "asha".
  final String search;
  final EmployeeFilter filter;
  final EmployeeSort sort;

  /// Whether anything hides employees (the sort only reorders them).
  bool get isFiltering => filter != EmployeeFilter.all || search.isNotEmpty;

  EmployeeQueryParam copyWith({
    String? search,
    EmployeeFilter? filter,
    EmployeeSort? sort,
  }) {
    return EmployeeQueryParam(
      search: search?.trim() ?? this.search,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
    );
  }

  Map<String, dynamic> toJson({required int page, required int perPage}) => {
    'page': page,
    'per_page': perPage,
    if (search.isNotEmpty) 'search': search,
    'filter': filter.apiValue,
    'sort': sort.apiValue,
  };

  @override
  Map<String, Object?> get fields => {
    'search': search,
    'filter': filter,
    'sort': sort,
  };
}
