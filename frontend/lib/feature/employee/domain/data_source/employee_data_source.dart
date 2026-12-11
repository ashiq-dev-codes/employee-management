import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';

/// Talks to the API for employees.
abstract class EmployeeDataSource {
  /// One page of employees matching [param]; search, filter and sort run on the server.
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  });

  /// Counts, departments and the two short lists for the Dashboard.
  Future<EmployeeSummaryModel> getSummary();

  /// The new employee, as the server saved it (code, service and highlight included).
  Future<EmployeeModel> addEmployee(EmployeeInput input);

  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input);

  Future<void> deleteEmployee(int id);
}
