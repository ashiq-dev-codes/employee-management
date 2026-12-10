part of 'employee_form_cubit.dart';

/// Saving the add / edit form.
sealed class EmployeeFormState with CorextraDataClass {
  const EmployeeFormState();

  @override
  Map<String, Object?> get fields => const {};
}

final class EmployeeFormIdle extends EmployeeFormState {
  const EmployeeFormIdle();
}

final class EmployeeFormSaving extends EmployeeFormState {
  const EmployeeFormSaving();
}

/// Saved: [employee] is the server's copy, with its code and highlight.
final class EmployeeFormSaved extends EmployeeFormState {
  const EmployeeFormSaved({required this.employee});

  final EmployeeModel employee;

  @override
  Map<String, Object?> get fields => {'employee': employee};
}

/// A `422` is shown under its fields ([fieldErrors]); anything else above the buttons.
final class EmployeeFormFailure extends EmployeeFormState {
  const EmployeeFormFailure({required this.error});

  final Object error;

  Map<String, String> get fieldErrors => ErrorHandler.fieldErrors(error);

  @override
  Map<String, Object?> get fields => {'error': error};
}
