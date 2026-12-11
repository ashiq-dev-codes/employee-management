import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_form/employee_form_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/employee_fixtures.dart';
import '../../../../../helpers/http_errors.dart';

void main() {
  late FakeEmployeeRepo repo;

  final input = EmployeeInput(
    name: 'Lina Haddad',
    email: 'lina@example.com',
    designation: 'Product Designer',
    department: 'Design',
    joiningDate: DateTime(2016, 12, 11),
    isActive: true,
  );
  final duplicateEmail = httpError(
    422,
    message: 'This email is already in use.',
    errors: {
      'email': ['This email is already in use.'],
    },
  );

  setUp(() => repo = FakeEmployeeRepo([sampleEmployees]));

  blocTest<EmployeeFormCubit, EmployeeFormState>(
    'without an id it adds, then holds the server copy',
    build: () => EmployeeFormCubit(repo: repo),
    act: (cubit) => cubit.save(input),
    expect: () => [
      const EmployeeFormSaving(),
      EmployeeFormSaved(employee: employeeFromInput(101, input)),
    ],
    verify: (_) => expect(repo.added, [input]),
  );

  blocTest<EmployeeFormCubit, EmployeeFormState>(
    'with an id it edits that employee',
    build: () => EmployeeFormCubit(repo: repo),
    act: (cubit) => cubit.save(input, id: 7),
    expect: () => [
      const EmployeeFormSaving(),
      EmployeeFormSaved(employee: employeeFromInput(7, input)),
    ],
    verify: (_) {
      expect(repo.updated, [(7, input)]);
      expect(repo.added, isEmpty);
    },
  );

  blocTest<EmployeeFormCubit, EmployeeFormState>(
    'a 422 fails with its field errors',
    build: () => EmployeeFormCubit(repo: repo..writeError = duplicateEmail),
    act: (cubit) => cubit.save(input),
    expect: () => [
      const EmployeeFormSaving(),
      EmployeeFormFailure(error: duplicateEmail),
    ],
    verify: (cubit) => expect(
      (cubit.state as EmployeeFormFailure).fieldErrors,
      {'email': 'This email is already in use.'},
    ),
  );

  blocTest<EmployeeFormCubit, EmployeeFormState>(
    'a second tap on Save while saving is ignored',
    build: () => EmployeeFormCubit(repo: repo),
    act: (cubit) => Future.wait([cubit.save(input), cubit.save(input)]),
    verify: (_) => expect(repo.added, hasLength(1)),
  );

  blocTest<EmployeeFormCubit, EmployeeFormState>(
    'editing a field after a failure clears the error',
    build: () => EmployeeFormCubit(repo: repo),
    seed: () => EmployeeFormFailure(error: offline),
    act: (cubit) => cubit.clearError(),
    expect: () => [const EmployeeFormIdle()],
  );

  blocTest<EmployeeFormCubit, EmployeeFormState>(
    'clearing with no error changes nothing',
    build: () => EmployeeFormCubit(repo: repo),
    act: (cubit) => cubit.clearError(),
    expect: () => <EmployeeFormState>[],
  );
}
