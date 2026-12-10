import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/employee_fixtures.dart';

void main() {
  test('sends trimmed values, a lower-case email and a plain date', () {
    final input = EmployeeInput(
      name: '  Lina Haddad ',
      email: ' Lina@Example.COM',
      designation: 'Designer ',
      department: ' Design',
      joiningDate: DateTime(2024, 3, 7),
      isActive: false,
    );

    expect(input.toJson(), {
      'name': 'Lina Haddad',
      'email': 'lina@example.com',
      'designation': 'Designer',
      'department': 'Design',
      'joining_date': '2024-03-07',
      'is_active': false,
    });
  });

  test("starts from an employee's values and compares by value", () {
    final a = EmployeeInput.fromEmployee(employee());
    final b = EmployeeInput.fromEmployee(employee());

    expect(a.name, 'Asha Rao');
    expect(a.joiningDate, DateTime(2019, 8, 9));
    expect(a, b);
  });
}
