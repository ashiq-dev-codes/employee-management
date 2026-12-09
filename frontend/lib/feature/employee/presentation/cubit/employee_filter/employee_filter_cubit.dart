import 'package:corextra/corextra.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_filter_state.dart';

/// The filter chip and search text of the employee list page (applied on the loaded list).
class EmployeeFilterCubit extends Cubit<EmployeeFilterState> {
  EmployeeFilterCubit() : super(const EmployeeFilterState());

  void setFilter(EmployeeFilter filter) =>
      emit(EmployeeFilterState(filter: filter, query: state.query));

  void search(String query) =>
      emit(EmployeeFilterState(filter: state.filter, query: query));

  void clear() => emit(const EmployeeFilterState());
}
