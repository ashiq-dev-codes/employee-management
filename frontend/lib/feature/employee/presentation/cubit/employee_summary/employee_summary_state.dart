part of 'employee_summary_cubit.dart';

/// The summary request. corextra's [CorextraDataClass] gives value equality.
sealed class EmployeeSummaryState with CorextraDataClass {
  const EmployeeSummaryState();

  @override
  Map<String, Object?> get fields => const {};
}

final class EmployeeSummaryInitial extends EmployeeSummaryState {
  const EmployeeSummaryInitial();
}

final class EmployeeSummaryLoading extends EmployeeSummaryState {
  const EmployeeSummaryLoading();
}

final class EmployeeSummaryLoaded extends EmployeeSummaryState {
  const EmployeeSummaryLoaded({required this.summary});

  final EmployeeSummaryModel summary;

  @override
  Map<String, Object?> get fields => {'summary': summary};
}

/// Show it with `ErrorHandler.getErrorMessage(error)`.
final class EmployeeSummaryFailure extends EmployeeSummaryState {
  const EmployeeSummaryFailure({required this.error});

  final Object error;

  @override
  Map<String, Object?> get fields => {'error': error};
}
