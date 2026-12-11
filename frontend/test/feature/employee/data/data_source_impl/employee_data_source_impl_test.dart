import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/feature/employee/data/data_source_impl/employee_data_source_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fake_api_server.dart';

void main() {
  final source = EmployeeDataSourceImpl();
  late FakeApiServer server;

  // The data source uses the app's one `api` client; only its transport is swapped.
  void answerWith(FakeApiServer fake) => api.httpClientAdapter = server = fake;

  const lina = {
    'id': 7,
    'employee_code': 'EMP-0007',
    'name': 'Lina Haddad',
    'email': 'lina@example.com',
    'designation': 'Product Designer',
    'department': 'Design',
    'joining_date': '2016-12-11',
    'is_active': true,
    'years_of_service': 10,
    'is_highlighted': true,
  };

  final input = EmployeeInput(
    name: ' Lina Haddad ',
    email: 'Lina@Example.com',
    designation: 'Product Designer',
    department: 'Design',
    joiningDate: DateTime(2016, 12, 11),
    isActive: true,
  );

  const body = {
    'name': 'Lina Haddad',
    'email': 'lina@example.com',
    'designation': 'Product Designer',
    'department': 'Design',
    'joining_date': '2016-12-11',
    'is_active': true,
  };

  test('the list reads every employee from the envelope', () async {
    answerWith(FakeApiServer(data: [lina, lina]));

    final employees = await source.getEmployees();

    expect(server.lastRequest.method, 'GET');
    expect(server.lastRequest.path, 'employees');
    expect(employees, hasLength(2));
    expect(employees.first.name, 'Lina Haddad');
    expect(employees.first.isHighlighted, isTrue);
  });

  test('items in the list that are not objects are skipped', () async {
    answerWith(FakeApiServer(data: [lina, 'oops', null]));

    expect(await source.getEmployees(), hasLength(1));
  });

  test(
    'an answer that is not the envelope is an error, never an empty list',
    () async {
      answerWith(FakeApiServer(body: '[]'));

      await expectLater(source.getEmployees(), throwsA(isA<FormatException>()));
    },
  );

  test('add posts the cleaned form and returns the server copy', () async {
    answerWith(FakeApiServer(status: 201, data: lina));

    final saved = await source.addEmployee(input);

    expect(server.lastRequest.method, 'POST');
    expect(server.lastRequest.path, 'employees');
    expect(server.lastRequest.data, body);
    expect(saved.employeeCode, 'EMP-0007');
  });

  test('edit puts the form to that employee', () async {
    answerWith(FakeApiServer(data: lina));

    await source.updateEmployee(7, input);

    expect(server.lastRequest.method, 'PUT');
    expect(server.lastRequest.path, 'employees/7');
    expect(server.lastRequest.data, body);
  });

  test('delete sends DELETE to that employee', () async {
    answerWith(FakeApiServer());

    await source.deleteEmployee(7);

    expect(server.lastRequest.method, 'DELETE');
    expect(server.lastRequest.path, 'employees/7');
  });
}
