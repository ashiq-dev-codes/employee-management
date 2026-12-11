import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';

/// `GET /api/employees/summary` (spec §4): the whole team at a glance, for the
/// Dashboard and the filter chips. Missing values read as zero or empty.
class EmployeeSummaryModel with CorextraJsonModel {
  EmployeeSummaryModel.fromJson(this.json);

  /// Builds a summary in code (tests), with the same keys as the API.
  EmployeeSummaryModel({
    int total = 0,
    int active = 0,
    int longService = 0,
    List<DepartmentCountModel> departments = const [],
    List<EmployeeModel> longServiceEmployees = const [],
    List<EmployeeModel> recentJoiners = const [],
  }) : json = {
         'total': total,
         'active': active,
         'inactive': total - active,
         'long_service': longService,
         'departments': [for (final d in departments) d.json],
         'long_service_employees': [
           for (final e in longServiceEmployees) e.json,
         ],
         'recent_joiners': [for (final e in recentJoiners) e.json],
       };

  @override
  final Map<String, dynamic> json;

  int get total => read('total') ?? 0;
  int get active => read('active') ?? 0;
  int get inactive => read('inactive') ?? 0;
  int get longService => read('long_service') ?? 0;

  /// By head count, then name (the server's order).
  List<DepartmentCountModel> get departments =>
      _list('departments', DepartmentCountModel.fromJson);

  /// Up to five, longest service first.
  List<EmployeeModel> get longServiceEmployees =>
      _list('long_service_employees', EmployeeModel.fromJson);

  /// Up to five, latest joining date first.
  List<EmployeeModel> get recentJoiners =>
      _list('recent_joiners', EmployeeModel.fromJson);

  /// Every department in use, A–Z, for the form's suggestions.
  List<String> get departmentNames => [
    for (final d in departments)
      if (d.name?.trim() case final name? when name.isNotEmpty) name,
  ]..sort();

  /// The number on a filter chip.
  int countFor(EmployeeFilter filter) => switch (filter) {
    EmployeeFilter.all => total,
    EmployeeFilter.longService => longService,
    EmployeeFilter.active => active,
    EmployeeFilter.inactive => inactive,
  };

  List<T> _list<T>(String key, T Function(Map<String, dynamic>) parse) =>
      switch (json[key]) {
        final List<dynamic> items =>
          items.whereType<Map<String, dynamic>>().map(parse).toList(),
        _ => const [],
      };
}

/// One department's head count and how many of them are long service.
class DepartmentCountModel with CorextraJsonModel {
  DepartmentCountModel.fromJson(this.json);

  DepartmentCountModel({String? name, int total = 0, int longService = 0})
    : json = {'name': name, 'total': total, 'long_service': longService};

  @override
  final Map<String, dynamic> json;

  String? get name => read('name');
  int get total => read('total') ?? 0;
  int get longService => read('long_service') ?? 0;
}
