import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Reloads the list in place, for pull to refresh and the Refresh button.
/// If it fails, the list stays on screen and a snackbar says why (except a
/// `401`: the app is already on its way to Login).
Future<void> refreshEmployees(BuildContext context) async {
  // Read before the await: the context may be gone when the call returns.
  final messenger = ScaffoldMessenger.of(context);
  final error = await context.read<EmployeeListCubit>().refresh();
  if (error == null || ErrorHandler.kindOf(error) == ErrorKind.unauthorized) {
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(ErrorHandler.getErrorMessage(error))),
    );
}
