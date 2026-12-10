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
/// is returned, anything else is thrown. The last item repeats.
class FakeEmployeeRepo implements EmployeeRepo {
  FakeEmployeeRepo(this.responses);

  final List<Object> responses;
  int calls = 0;

  @override
  Future<List<EmployeeModel>> getEmployees() async {
    final response = responses[calls.clamp(0, responses.length - 1)];
    calls++;
    if (response is List<EmployeeModel>) return response;
    throw response;
  }
}
