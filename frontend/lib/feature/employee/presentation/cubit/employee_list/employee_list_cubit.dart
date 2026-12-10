import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_list_state.dart';

/// The loaded employees, shared by the Dashboard and Employees pages: load,
/// refresh, and in-place updates after an add, edit or delete.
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

  /// Puts the employee the server returned after an add or edit into the
  /// list, replacing the old copy. Its highlight comes from the server.
  void upsert(EmployeeModel employee) {
    final current = state;
    if (current is! EmployeeListSuccess) return;
    final others = current.employees.where((e) => e.id != employee.id);
    emit(EmployeeListSuccess(employees: [...others, employee]));
  }

  /// Deletes on the server, then from the list. Returns the error when it
  /// fails (the row stays and the page explains why), or null.
  Future<Object?> delete(EmployeeModel employee) async {
    final id = employee.id;
    if (id == null) return null;
    try {
      await repo.deleteEmployee(id);
    } catch (e) {
      return e;
    }
    final current = state;
    if (!isClosed && current is EmployeeListSuccess) {
      emit(
        EmployeeListSuccess(
          employees: current.employees.where((e) => e.id != id).toList(),
        ),
      );
    }
    return null;
  }
}
