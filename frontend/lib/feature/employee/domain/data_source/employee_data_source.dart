import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';

/// Talks to the API for employees.
abstract class EmployeeDataSource {
  /// Every employee, sorted by name by the backend.
  Future<List<EmployeeModel>> getEmployees();

  /// The new employee, as the server saved it (code, service and highlight included).
  Future<EmployeeModel> addEmployee(EmployeeInput input);

  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input);

  Future<void> deleteEmployee(int id);
}
