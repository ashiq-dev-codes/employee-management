import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_form_state.dart';

/// Saves the add / edit form: adds when [id] is null, updates otherwise.
class EmployeeFormCubit extends Cubit<EmployeeFormState> {
  EmployeeFormCubit({required this.repo}) : super(const EmployeeFormIdle());

  final EmployeeRepo repo;

  Future<void> save(EmployeeInput input, {int? id}) async {
    if (state is EmployeeFormSaving) return;
    emit(const EmployeeFormSaving());
    try {
      final employee = id == null
          ? await repo.addEmployee(input)
          : await repo.updateEmployee(id, input);
      if (!isClosed) emit(EmployeeFormSaved(employee: employee));
    } catch (e) {
      if (!isClosed) emit(EmployeeFormFailure(error: e));
    }
  }

  /// Editing a field after a failed save clears the old error.
  void clearError() {
    if (state is EmployeeFormFailure) emit(const EmployeeFormIdle());
  }
}
