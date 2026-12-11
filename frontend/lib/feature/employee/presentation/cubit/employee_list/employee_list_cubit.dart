import 'dart:async';

import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_list_state.dart';

/// The Employees page's list: its query (search, filter, sort) and the pages
/// loaded so far. A new query starts again at page 1; [loadMore] adds the next.
class EmployeeListCubit extends Cubit<EmployeeListState> {
  EmployeeListCubit({required this.repo}) : super(const EmployeeListInitial());

  final EmployeeRepo repo;

  static const perPage = 20;

  /// Waits for a pause in typing before asking the server.
  static const searchDelay = Duration(milliseconds: 350);

  // Bumped by every page-1 request: an answer for an older one is dropped,
  // so a slow "as" can't replace a newer "asha".
  int _request = 0;
  Timer? _searchTimer;
  String? _pendingSearch;

  EmployeeQueryParam get query => state.query;

  /// Page 1 for the current query, with the skeleton (first load and Retry).
  Future<void> getEmployees() => _load(query);

  Future<void> setFilter(EmployeeFilter filter) =>
      _load(query.copyWith(filter: filter));

  Future<void> setSort(EmployeeSort sort) => _load(query.copyWith(sort: sort));

  void search(String text) {
    _pendingSearch = text;
    _searchTimer?.cancel();
    _searchTimer = Timer(searchDelay, () {
      if (text.trim() == query.search) {
        _pendingSearch = null; // only spaces changed: nothing to ask
      } else {
        _load(query);
      }
    });
  }

  /// Shows everyone again; the sort order stays as the user chose it.
  Future<void> clear() {
    _pendingSearch = null;
    return _load(EmployeeQueryParam(sort: query.sort));
  }

  /// The next page, added to the end (the list's pull-up footer calls it).
  /// Returns the error when it fails, so the footer can offer a retry; the
  /// list stays as it was.
  Future<Object?> loadMore() async {
    final current = state;
    if (current is! EmployeeListSuccess || !current.hasMore) return null;
    final request = _request;
    try {
      final next = await repo.getEmployees(
        param: current.query,
        page: current.page + 1,
        perPage: perPage,
      );
      // Dropped if the query changed meanwhile: page 1 of it is on its way.
      final latest = state;
      if (!isClosed && request == _request && latest is EmployeeListSuccess) {
        emit(latest.append(next));
      }
      return null;
    } catch (e) {
      return e;
    }
  }

  /// Page 1 again, with the list kept on screen while it loads (pull to
  /// refresh, and after an add). Returns the error when it fails, or null.
  Future<Object?> refresh() async {
    if (state is! EmployeeListSuccess) {
      await getEmployees();
      return null;
    }
    final request = ++_request;
    try {
      final page = await repo.getEmployees(
        param: query,
        page: 1,
        perPage: perPage,
      );
      if (!isClosed && request == _request) emit(_success(query, page));
      return null;
    } catch (e) {
      return e;
    }
  }

  /// Replaces an edited employee in place with the server's copy.
  void upsert(EmployeeModel employee) {
    final current = state;
    if (current is! EmployeeListSuccess) return;
    emit(
      current.copyWith(
        employees: [
          for (final e in current.employees) e.id == employee.id ? employee : e,
        ],
      ),
    );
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
        current.copyWith(
          employees: current.employees.where((e) => e.id != id).toList(),
          total: current.total - 1,
        ),
      );
    }
    return null;
  }

  @override
  Future<void> close() {
    _searchTimer?.cancel();
    return super.close();
  }

  Future<void> _load(EmployeeQueryParam next) async {
    _searchTimer?.cancel();
    // Text typed but not yet sent goes with this request, so a chip tapped
    // mid-typing doesn't lose it.
    final query = switch (_pendingSearch) {
      final text? => next.copyWith(search: text),
      null => next,
    };
    _pendingSearch = null;
    final request = ++_request;

    emit(EmployeeListLoading(query: query));
    try {
      final page = await repo.getEmployees(
        param: query,
        page: 1,
        perPage: perPage,
      );
      if (!isClosed && request == _request) emit(_success(query, page));
    } catch (e) {
      if (!isClosed && request == _request) {
        emit(EmployeeListFailure(query: query, error: e));
      }
    }
  }

  static EmployeeListSuccess _success(
    EmployeeQueryParam query,
    EmployeePageModel page,
  ) => EmployeeListSuccess(
    query: query,
    employees: page.employees,
    page: page.currentPage,
    lastPage: page.lastPage,
    total: page.total,
  );
}
