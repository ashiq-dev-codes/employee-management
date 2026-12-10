import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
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

/// Answers each `getEmployees()` call with the next item in [responses]: a list
/// is returned, anything else is thrown. The last item repeats. Writes record
/// their input and answer like the server would, or throw [writeError].
class FakeEmployeeRepo implements EmployeeRepo {
  FakeEmployeeRepo(this.responses, {this.writeError});

  final List<Object> responses;
  Object? writeError;
  int calls = 0;
  final added = <EmployeeInput>[];
  final updated = <(int, EmployeeInput)>[];
  final deleted = <int>[];

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    final response = responses[calls.clamp(0, responses.length - 1)];
    calls++;
    if (response is List<EmployeeModel>) return response;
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
