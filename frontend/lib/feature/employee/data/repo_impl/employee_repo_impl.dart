import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/data_source/employee_data_source.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';

/// Gets employees from the remote data source.
class EmployeeRepoImpl implements EmployeeRepo {
  EmployeeRepoImpl({required this.remote});

  final EmployeeDataSource remote;

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      return await remote.getEmployees();
    } catch (e) {
      rethrow;
    }
  }
}
