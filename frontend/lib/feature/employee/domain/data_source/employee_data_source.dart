import 'package:employee_management/core/model/employee/employee_model.dart';

/// Talks to the API for employees.
abstract class EmployeeDataSource {
  /// Every employee, sorted by name by the backend.
  Future<List<EmployeeModel>> getEmployees();
}
