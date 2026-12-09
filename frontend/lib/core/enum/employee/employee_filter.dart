import 'package:employee_management/core/model/employee/employee_model.dart';

/// The filter chips above the employee list.
enum EmployeeFilter {
  all('All'),
  longService('Long service'),
  active('Active'),
  inactive('Inactive');

  const EmployeeFilter(this.label);

  final String label;

  bool matches(EmployeeModel employee) => switch (this) {
    EmployeeFilter.all => true,
    EmployeeFilter.longService => employee.isHighlighted,
    EmployeeFilter.active => employee.isActive,
    EmployeeFilter.inactive => !employee.isActive,
  };
}
