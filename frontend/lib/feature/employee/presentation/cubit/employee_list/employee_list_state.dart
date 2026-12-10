part of 'employee_list_cubit.dart';

/// The employee list request. corextra's [CorextraDataClass] gives value equality.
sealed class EmployeeListState with CorextraDataClass {
  const EmployeeListState();

  @override
  Map<String, Object?> get fields => const {};
}

final class EmployeeListInitial extends EmployeeListState {
  const EmployeeListInitial();
}

final class EmployeeListLoading extends EmployeeListState {
  const EmployeeListLoading();
}

final class EmployeeListSuccess extends EmployeeListState {
  const EmployeeListSuccess({required this.employees});

  final List<EmployeeModel> employees;

  int get activeCount => employees.where((e) => e.isActive).length;
  int get highlightedCount => employees.where((e) => e.isHighlighted).length;

  int countFor(EmployeeFilter filter) => employees.where(filter.matches).length;

  /// Every department in use, A–Z, for the form's suggestions.
  List<String> get departments => {
    for (final e in employees)
      if (e.department?.trim() case final d? when d.isNotEmpty) d,
  }.toList()..sort();

  @override
  Map<String, Object?> get fields => {'employees': employees};
}

/// Show it with `ErrorHandler.getErrorMessage(error)`.
final class EmployeeListFailure extends EmployeeListState {
  const EmployeeListFailure({required this.error});

  final Object error;

  @override
  Map<String, Object?> get fields => {'error': error};
}
