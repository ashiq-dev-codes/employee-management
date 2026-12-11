import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/feature/employee/data/data_source_impl/employee_data_source_impl.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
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

  const meta = {'current_page': 2, 'per_page': 20, 'total': 42, 'last_page': 3};

  Future<EmployeePageModel> getPage({
    EmployeeQueryParam param = const EmployeeQueryParam(),
    int page = 2,
  }) => source.getEmployees(param: param, page: page, perPage: 20);

  test('the list sends the page, size and query as parameters', () async {
    answerWith(FakeApiServer(data: [lina], meta: meta));

    await getPage(
      param: const EmployeeQueryParam(
        search: 'lina',
        filter: EmployeeFilter.longService,
        sort: EmployeeSort.newest,
      ),
    );

    expect(server.lastRequest.method, 'GET');
    expect(server.lastRequest.path, 'employees');
    expect(server.lastRequest.queryParameters, {
      'page': 2,
      'per_page': 20,
      'search': 'lina',
      'filter': 'long_service',
      'sort': 'newest',
    });
  });

  test('an empty search is left out of the parameters', () async {
    answerWith(FakeApiServer(data: [lina], meta: meta));

    await getPage(page: 1);

    expect(server.lastRequest.queryParameters, {
      'page': 1,
      'per_page': 20,
      'filter': 'all',
      'sort': 'name',
    });
  });

  test(
    'the list reads the employees from data and the page from meta',
    () async {
      answerWith(FakeApiServer(data: [lina, lina], meta: meta));

      final page = await getPage();

      expect(page.employees, hasLength(2));
      expect(page.employees.first.name, 'Lina Haddad');
      expect(page.employees.first.isHighlighted, isTrue);
      expect(page.currentPage, 2);
      expect(page.lastPage, 3);
      expect(page.total, 42);
      expect(page.hasMore, isTrue);
    },
  );

  test('items in the list that are not objects are skipped', () async {
    answerWith(FakeApiServer(data: [lina, 'oops', null], meta: meta));

    expect((await getPage()).employees, hasLength(1));
  });

  test(
    'an answer that is not the envelope, or has no meta, is an error',
    () async {
      answerWith(FakeApiServer(body: '[]'));
      await expectLater(getPage(), throwsA(isA<FormatException>()));

      answerWith(FakeApiServer(data: [lina]));
      await expectLater(getPage(), throwsA(isA<FormatException>()));
    },
  );

  test('the summary reads counts, departments and both short lists', () async {
    answerWith(
      FakeApiServer(
        data: {
          'total': 3,
          'active': 2,
          'inactive': 1,
          'long_service': 1,
          'departments': [
            {'name': 'Design', 'total': 2, 'long_service': 1},
            {'name': 'Product', 'total': 1, 'long_service': 0},
          ],
          'long_service_employees': [lina],
          'recent_joiners': [lina, 'oops'],
        },
      ),
    );

    final summary = await source.getSummary();

    expect(server.lastRequest.method, 'GET');
    expect(server.lastRequest.path, 'employees/summary');
    expect(summary.total, 3);
    expect(summary.countFor(EmployeeFilter.inactive), 1);
    expect(summary.countFor(EmployeeFilter.longService), 1);
    expect(summary.departments.first.name, 'Design');
    expect(summary.departments.first.longService, 1);
    expect(summary.departmentNames, ['Design', 'Product']);
    expect(summary.longServiceEmployees.single.employeeCode, 'EMP-0007');
    expect(summary.recentJoiners, hasLength(1));
  });

  test(
    'a summary with missing values reads as zeros and empty lists',
    () async {
      answerWith(FakeApiServer(data: <String, Object?>{}));

      final summary = await source.getSummary();

      expect(summary.total, 0);
      expect(summary.departments, isEmpty);
      expect(summary.recentJoiners, isEmpty);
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
