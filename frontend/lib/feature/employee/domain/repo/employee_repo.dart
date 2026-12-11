import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';

/// What the cubits use to read and change employees; tests pass a fake.
abstract class EmployeeRepo {
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  });

  Future<EmployeeSummaryModel> getSummary();

  Future<EmployeeModel> addEmployee(EmployeeInput input);

  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input);

  Future<void> deleteEmployee(int id);
}
