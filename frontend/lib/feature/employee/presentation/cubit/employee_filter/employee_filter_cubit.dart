import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_filter_state.dart';

/// The filter chip, search text and sort order of the employee list page (applied on the loaded list).
class EmployeeFilterCubit extends Cubit<EmployeeFilterState> {
  EmployeeFilterCubit() : super(const EmployeeFilterState());

  void setFilter(EmployeeFilter filter) => emit(state.copyWith(filter: filter));

  void search(String query) => emit(state.copyWith(query: query));

  void setSort(EmployeeSort sort) => emit(state.copyWith(sort: sort));

  /// Shows everyone again; the sort order stays as the user chose it.
  void clear() => emit(EmployeeFilterState(sort: state.sort));
}
