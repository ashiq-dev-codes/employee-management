import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Reloads the summary and page 1 of the list in place, for pull to refresh
/// and the Refresh button. What's on screen stays; a snackbar says it worked,
/// or why it didn't (except a `401`: the app is already on its way to Login).
Future<void> refreshEmployees(BuildContext context) async {
  // Read before the await: the context may be gone when the call returns.
  final messenger = ScaffoldMessenger.of(context);
  final list = context.read<EmployeeListCubit>();
  final summary = context.read<EmployeeSummaryCubit>();

  // A local API answers in ~50 ms: the spinner would never be seen.
  final (listError, summaryError, _) = await (
    list.refresh(),
    summary.refresh(),
    Future<void>.delayed(kMinBusy),
  ).wait;
  final error = listError ?? summaryError;

  if (error != null && ErrorHandler.kindOf(error) == ErrorKind.unauthorized) {
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          error == null
              ? 'Employee list updated.'
              : ErrorHandler.getErrorMessage(error),
        ),
      ),
    );
}
