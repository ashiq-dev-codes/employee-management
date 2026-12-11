import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/domain/data_source/employee_data_source.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';

/// Reads and changes employees through the remote data source.
class EmployeeRepoImpl implements EmployeeRepo {
  EmployeeRepoImpl({required this.remote});

  final EmployeeDataSource remote;

  @override
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  }) async {
    try {
      return await remote.getEmployees(
        param: param,
        page: page,
        perPage: perPage,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<EmployeeSummaryModel> getSummary() async {
    try {
      return await remote.getSummary();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<EmployeeModel> addEmployee(EmployeeInput input) async {
    try {
      return await remote.addEmployee(input);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input) async {
    try {
      return await remote.updateEmployee(id, input);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteEmployee(int id) async {
    try {
      await remote.deleteEmployee(id);
    } catch (e) {
      rethrow;
    }
  }
}
