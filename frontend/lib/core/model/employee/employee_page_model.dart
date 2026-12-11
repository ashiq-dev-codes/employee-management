import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';

/// One page of `GET /api/employees` (spec §4): its [employees], and where the
/// page sits, read from `meta` by corextra.
class EmployeePageModel with CorextraJsonModel {
  EmployeePageModel.fromJson(this.json, {required this.employees});

  /// Builds a page in code (tests), with the same `meta` keys as the API.
  EmployeePageModel({
    required this.employees,
    int currentPage = 1,
    int lastPage = 1,
    int? total,
  }) : json = {
         'current_page': currentPage,
         'last_page': lastPage,
         'total': total ?? employees.length,
       };

  /// The `meta` object.
  @override
  final Map<String, dynamic> json;

  final List<EmployeeModel> employees;

  int get currentPage => read('current_page') ?? 1;
  int get lastPage => read('last_page') ?? 1;
  int get total => read('total') ?? employees.length;

  bool get hasMore => currentPage < lastPage;
}
