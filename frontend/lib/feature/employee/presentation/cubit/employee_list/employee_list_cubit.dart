import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_list_state.dart';

/// Loads every employee for the employee list page.
class EmployeeListCubit extends Cubit<EmployeeListState> {
  EmployeeListCubit({required this.repo}) : super(const EmployeeListInitial());

  final EmployeeRepo repo;

  /// First load and Retry: shows the skeleton while it waits.
  Future<void> getEmployees() async {
    emit(const EmployeeListLoading());
    try {
      final employees = await repo.getEmployees();
      if (!isClosed) emit(EmployeeListSuccess(employees: employees));
    } catch (e) {
      if (!isClosed) emit(EmployeeListFailure(error: e));
    }
  }

  /// Pull to refresh: the current list stays on screen while it loads. Returns
  /// the error when it fails (the page shows it in a snackbar), or null.
  Future<Object?> refresh() async {
    if (state is! EmployeeListSuccess) {
      await getEmployees();
      return null;
    }
    try {
      final employees = await repo.getEmployees();
      if (!isClosed) emit(EmployeeListSuccess(employees: employees));
      return null;
    } catch (e) {
      return e;
    }
  }
}
