import 'package:employee_management/core/model/employee/employee_model.dart';

/// The orders the employee list can be sorted in.
enum EmployeeSort {
  name('Name A–Z'),
  longestService('Longest service'),
  newest('Newest first');

  const EmployeeSort(this.label);

  final String label;

  int compare(EmployeeModel a, EmployeeModel b) => switch (this) {
    EmployeeSort.name => _byName(a, b),
    EmployeeSort.longestService => _byJoiningDate(a, b, newestFirst: false),
    EmployeeSort.newest => _byJoiningDate(a, b, newestFirst: true),
  };

  // A missing date sorts last; equal dates fall back to the name, so the order is stable.
  static int _byJoiningDate(
    EmployeeModel a,
    EmployeeModel b, {
    required bool newestFirst,
  }) {
    final (first, second) = (a.joiningDate, b.joiningDate);
    if (first == null || second == null) {
      if (first == second) return _byName(a, b);
      return first == null ? 1 : -1;
    }
    final order = newestFirst
        ? second.compareTo(first)
        : first.compareTo(second);
    return order != 0 ? order : _byName(a, b);
  }

  static int _byName(EmployeeModel a, EmployeeModel b) =>
      (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase());
}
