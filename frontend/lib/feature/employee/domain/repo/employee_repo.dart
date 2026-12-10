import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';

/// What the cubits use to read and change employees; tests pass a fake.
abstract class EmployeeRepo {
  Future<List<EmployeeModel>> getEmployees();

  Future<EmployeeModel> addEmployee(EmployeeInput input);

  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input);

  Future<void> deleteEmployee(int id);
}
