import 'package:dio/dio.dart';
import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/data_source/employee_data_source.dart';
import 'package:employee_management/shared/utils/extension/response_extensions.dart';

const String getEmployeesApi = 'employees';

/// Calls the Laravel API for employees.
class EmployeeDataSourceImpl implements EmployeeDataSource {
  EmployeeDataSourceImpl();

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      final Response response = await api.get(getEmployeesApi);

      return response
          .extractListData()
          .whereType<Map<String, dynamic>>()
          .map(EmployeeModel.fromJson)
          .toList();
    } catch (e) {
      rethrow;
    }
  }
}
