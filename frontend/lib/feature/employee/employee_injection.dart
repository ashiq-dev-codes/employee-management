import 'package:employee_management/feature/employee/data/data_source_impl/employee_data_source_impl.dart';
import 'package:employee_management/feature/employee/data/repo_impl/employee_repo_impl.dart';
import 'package:employee_management/feature/employee/domain/data_source/employee_data_source.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_form/employee_form_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the employee feature.
void initEmployeeInjection(GetIt sl) {
  //* Cubits: a fresh one each time the home page or a form opens.
  sl.registerFactory(() => EmployeeListCubit(repo: sl()));
  sl.registerFactory(() => EmployeeSummaryCubit(repo: sl()));
  sl.registerFactory(() => EmployeeFormCubit(repo: sl()));

  //* Repository
  sl.registerLazySingleton<EmployeeRepo>(() => EmployeeRepoImpl(remote: sl()));

  //* Data sources
  sl.registerLazySingleton<EmployeeDataSource>(EmployeeDataSourceImpl.new);
}
