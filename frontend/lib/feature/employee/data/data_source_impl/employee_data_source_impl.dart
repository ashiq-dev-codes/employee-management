import 'package:dio/dio.dart';
import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/domain/data_source/employee_data_source.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';

const String employeesApi = 'employees';
const String employeesSummaryApi = 'employees/summary';
String employeeApi(int id) => 'employees/$id';

/// Calls the Laravel API for employees.
class EmployeeDataSourceImpl implements EmployeeDataSource {
  EmployeeDataSourceImpl();

  @override
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  }) async {
    try {
      final Response response = await api.get(
        employeesApi,
        queryParameters: param.toJson(page: page, perPage: perPage),
      );

      return EmployeePageModel.fromJson(
        response.extractMeta(),
        employees: response
            .extractListData()
            .whereType<Map<String, dynamic>>()
            .map(EmployeeModel.fromJson)
            .toList(),
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<EmployeeSummaryModel> getSummary() async {
    try {
      final Response response = await api.get(employeesSummaryApi);
      return EmployeeSummaryModel.fromJson(response.extractMapData());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<EmployeeModel> addEmployee(EmployeeInput input) async {
    try {
      final Response response = await api.post(
        employeesApi,
        data: input.toJson(),
      );
      return EmployeeModel.fromJson(response.extractMapData());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input) async {
    try {
      final Response response = await api.put(
        employeeApi(id),
        data: input.toJson(),
      );
      return EmployeeModel.fromJson(response.extractMapData());
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteEmployee(int id) async {
    try {
      await api.delete(employeeApi(id));
    } catch (e) {
      rethrow;
    }
  }
}
