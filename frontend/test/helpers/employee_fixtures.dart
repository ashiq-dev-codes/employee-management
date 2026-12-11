import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/domain/repo/employee_repo.dart';

/// One employee with sensible defaults; override only what a test cares about.
EmployeeModel employee({
  int id = 1,
  String name = 'Asha Rao',
  String designation = 'Engineering Manager',
  String department = 'Engineering',
  bool isActive = true,
  int yearsOfService = 7,
  bool isHighlighted = true,
  DateTime? joiningDate,
}) {
  return EmployeeModel(
    id: id,
    employeeCode: 'EMP-${id.toString().padLeft(4, '0')}',
    name: name,
    email: '${name.toLowerCase().replaceAll(' ', '.')}@example.com',
    designation: designation,
    department: department,
    joiningDate: joiningDate ?? DateTime(2019, 8, 9),
    isActive: isActive,
    yearsOfService: yearsOfService,
    isHighlighted: isHighlighted,
  );
}

/// A mix covering every filter: long service, active only, inactive.
final sampleEmployees = [
  employee(id: 1, name: 'Asha Rao'),
  employee(
    id: 2,
    name: 'Rahul Menon',
    designation: 'Backend Engineer',
    yearsOfService: 5,
    isHighlighted: false,
    joiningDate: DateTime(2021, 6, 1),
  ),
  employee(
    id: 3,
    name: 'Meera Iyer',
    designation: 'Recruiter',
    department: 'People',
    isActive: false,
    yearsOfService: 10,
    isHighlighted: false,
    joiningDate: DateTime(2016, 3, 1),
  ),
];

/// The summary that matches [sampleEmployees]: 3 people, 2 active, 1 long
/// service, in Engineering (2) and People (1).
final sampleSummary = EmployeeSummaryModel(
  total: 3,
  active: 2,
  longService: 1,
  departments: [
    DepartmentCountModel(name: 'Engineering', total: 2, longService: 1),
    DepartmentCountModel(name: 'People', total: 1),
  ],
  longServiceEmployees: [sampleEmployees.first],
  recentJoiners: [sampleEmployees[1], sampleEmployees.first],
);

/// One `getEmployees()` call, as the fake received it.
typedef EmployeeListRequest = ({
  EmployeeQueryParam param,
  int page,
  int perPage,
});

/// Answers each `getEmployees()` call with the next item in [pages] and each
/// `getSummary()` with the next in [summaries]; the last item repeats. A
/// [EmployeePageModel] or [EmployeeSummaryModel] is returned, a plain list is
/// a single page, anything else is thrown. Every call is recorded. Writes
/// record their input and answer like the server would, or throw [writeError].
class FakeEmployeeRepo implements EmployeeRepo {
  FakeEmployeeRepo(this.pages, {List<Object>? summaries, this.writeError})
    : summaries = summaries ?? [sampleSummary];

  final List<Object> pages;
  final List<Object> summaries;
  Object? writeError;
  final requests = <EmployeeListRequest>[];
  int summaryCalls = 0;
  final added = <EmployeeInput>[];
  final updated = <(int, EmployeeInput)>[];
  final deleted = <int>[];

  int get calls => requests.length;

  @override
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  }) async {
    final response = _next(pages, requests.length);
    requests.add((param: param, page: page, perPage: perPage));
    return switch (response) {
      final EmployeePageModel model => model,
      final List<EmployeeModel> employees => EmployeePageModel(
        employees: employees,
        currentPage: page,
        lastPage: page,
      ),
      final error => throw error,
    };
  }

  @override
  Future<EmployeeSummaryModel> getSummary() async {
    final response = _next(summaries, summaryCalls++);
    if (response is EmployeeSummaryModel) return response;
    throw response;
  }

  @override
  Future<EmployeeModel> addEmployee(EmployeeInput input) async {
    _throwIfFailing();
    added.add(input);
    return employeeFromInput(100 + added.length, input);
  }

  @override
  Future<EmployeeModel> updateEmployee(int id, EmployeeInput input) async {
    _throwIfFailing();
    updated.add((id, input));
    return employeeFromInput(id, input);
  }

  @override
  Future<void> deleteEmployee(int id) async {
    _throwIfFailing();
    deleted.add(id);
  }

  static Object _next(List<Object> answers, int call) =>
      answers[call.clamp(0, answers.length - 1)];

  void _throwIfFailing() {
    if (writeError case final error?) throw error;
  }
}

/// What the server answers after saving [input] as employee [id].
EmployeeModel employeeFromInput(int id, EmployeeInput input) => employee(
  id: id,
  name: input.name.trim(),
  designation: input.designation.trim(),
  department: input.department.trim(),
  isActive: input.isActive,
  joiningDate: input.joiningDate,
  yearsOfService: 0,
  isHighlighted: false,
);
