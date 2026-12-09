import 'package:employee_management/core/model/employee/employee_model.dart';

/// What the cubits use to get employees; tests pass a fake that implements it.
abstract class EmployeeRepo {
  Future<List<EmployeeModel>> getEmployees();
}
