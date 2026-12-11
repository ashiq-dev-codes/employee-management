import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_summary_state.dart';

/// The team summary: the Dashboard, the Employees stat cards and the chip
/// counts all read it, so it's one request for both pages.
class EmployeeSummaryCubit extends Cubit<EmployeeSummaryState> {
  EmployeeSummaryCubit({required this.repo})
    : super(const EmployeeSummaryInitial());

  final EmployeeRepo repo;

  EmployeeSummaryModel? get summary => switch (state) {
    EmployeeSummaryLoaded(:final summary) => summary,
    _ => null,
  };

  /// First load and Retry: the skeleton while it waits.
  Future<void> getSummary() async {
    emit(const EmployeeSummaryLoading());
    try {
      final summary = await repo.getSummary();
      if (!isClosed) emit(EmployeeSummaryLoaded(summary: summary));
    } catch (e) {
      if (!isClosed) emit(EmployeeSummaryFailure(error: e));
    }
  }

  /// After a refresh or a change: the current numbers stay until the new ones
  /// arrive. Returns the error when it fails, or null.
  Future<Object?> refresh() async {
    if (state is! EmployeeSummaryLoaded) {
      await getSummary();
      return null;
    }
    try {
      final summary = await repo.getSummary();
      if (!isClosed) emit(EmployeeSummaryLoaded(summary: summary));
      return null;
    } catch (e) {
      return e;
    }
  }
}
