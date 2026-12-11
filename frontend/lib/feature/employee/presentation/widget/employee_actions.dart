import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_form/employee_form.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

// The add, edit and delete flows, shared by the header buttons, the table's
// row menu, the details and the empty state. Each reads what it needs from
// [context] before the first await, since the context may be gone after it.

/// Opens the add form; then reloads page 1 (where the new employee lands
/// depends on the sort) and the summary.
Future<void> addEmployee(BuildContext context) async {
  final list = context.read<EmployeeListCubit>();
  final summary = context.read<EmployeeSummaryCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final saved = await showEmployeeForm(
    context,
    departments: _departments(summary),
  );
  if (saved == null) return;
  _say(messenger, '${saved.displayName} added');
  await (list.refresh(), summary.refresh()).wait;
}

/// Opens the edit form, then replaces the employee in place and refreshes
/// the summary quietly.
Future<void> editEmployee(BuildContext context, EmployeeModel employee) async {
  final list = context.read<EmployeeListCubit>();
  final summary = context.read<EmployeeSummaryCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final saved = await showEmployeeForm(
    context,
    employee: employee,
    departments: _departments(summary),
  );
  if (saved == null) return;
  list.upsert(saved);
  _say(messenger, 'Changes saved');
  await summary.refresh();
}

/// Asks first; deletes on the server, then from the list. A failure keeps
/// the row and says why.
Future<void> deleteEmployee(
  BuildContext context,
  EmployeeModel employee,
) async {
  final list = context.read<EmployeeListCubit>();
  final summary = context.read<EmployeeSummaryCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await _confirmDelete(context, employee);
  if (!confirmed) return;
  final error = await list.delete(employee);
  // A 401 needs no message: the app is already on its way to Login.
  if (error != null && ErrorHandler.kindOf(error) == ErrorKind.unauthorized) {
    return;
  }
  _say(
    messenger,
    error == null
        ? '${employee.displayName} deleted'
        : ErrorHandler.getErrorMessage(error),
  );
  if (error == null) await summary.refresh();
}

List<String> _departments(EmployeeSummaryCubit summary) =>
    summary.summary?.departmentNames ?? const [];

void _say(ScaffoldMessengerState messenger, String message) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

Future<bool> _confirmDelete(
  BuildContext context,
  EmployeeModel employee,
) async {
  final colors = Theme.of(context).colorScheme;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Delete ${employee.displayName}?'),
      content: const Text(
        "This removes their employee record and account. This can't be undone.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
