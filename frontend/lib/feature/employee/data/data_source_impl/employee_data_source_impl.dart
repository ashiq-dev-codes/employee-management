import 'package:dio/dio.dart';
import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/data_source/employee_data_source.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';

const String employeesApi = 'employees';
String employeeApi(int id) => 'employees/$id';

/// Calls the Laravel API for employees.
class EmployeeDataSourceImpl implements EmployeeDataSource {
  EmployeeDataSourceImpl();

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      final Response response = await api.get(employeesApi);

      return response
          .extractListData()
          .whereType<Map<String, dynamic>>()
          .map(EmployeeModel.fromJson)
          .toList();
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
