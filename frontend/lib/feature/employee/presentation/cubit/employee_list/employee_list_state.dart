part of 'employee_list_cubit.dart';

/// The employee list request; every state carries the [query] it is for, so
/// the search and chips show it while a page loads. corextra's
/// [CorextraDataClass] gives value equality.
sealed class EmployeeListState with CorextraDataClass {
  const EmployeeListState({required this.query});

  final EmployeeQueryParam query;

  @override
  Map<String, Object?> get fields => {'query': query};
}

final class EmployeeListInitial extends EmployeeListState {
  const EmployeeListInitial() : super(query: const EmployeeQueryParam());
}

/// Page 1 is loading: the list area shows the skeleton.
final class EmployeeListLoading extends EmployeeListState {
  const EmployeeListLoading({required super.query});
}

final class EmployeeListSuccess extends EmployeeListState {
  const EmployeeListSuccess({
    required super.query,
    required this.employees,
    required this.page,
    required this.lastPage,
    required this.total,
  });

  /// Every page loaded so far, in the server's order.
  final List<EmployeeModel> employees;

  /// The last page loaded.
  final int page;
  final int lastPage;

  /// How many match the query on the server.
  final int total;

  bool get hasMore => page < lastPage;

  /// Adds the next page, skipping anyone already shown (the data may have
  /// shifted between pages).
  EmployeeListSuccess append(EmployeePageModel next) {
    final shown = {for (final e in employees) e.id};
    return copyWith(
      employees: [
        ...employees,
        ...next.employees.where((e) => !shown.contains(e.id)),
      ],
      page: next.currentPage,
      lastPage: next.lastPage,
      total: next.total,
    );
  }

  EmployeeListSuccess copyWith({
    List<EmployeeModel>? employees,
    int? page,
    int? lastPage,
    int? total,
  }) {
    return EmployeeListSuccess(
      query: query,
      employees: employees ?? this.employees,
      page: page ?? this.page,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
    );
  }

  @override
  Map<String, Object?> get fields => {
    'query': query,
    'employees': employees,
    'page': page,
    'lastPage': lastPage,
    'total': total,
  };
}

/// Show it with `ErrorHandler.getErrorMessage(error)`.
final class EmployeeListFailure extends EmployeeListState {
  const EmployeeListFailure({required super.query, required this.error});

  final Object error;

  @override
  Map<String, Object?> get fields => {'query': query, 'error': error};
}
