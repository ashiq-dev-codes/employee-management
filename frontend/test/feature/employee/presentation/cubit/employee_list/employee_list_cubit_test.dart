import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/employee_fixtures.dart';

void main() {
  final error = Exception('server down');

  test('starts in Initial', () {
    expect(
      EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees])).state,
      const EmployeeListInitial(),
    );
  });

  group('getEmployees', () {
    blocTest<EmployeeListCubit, EmployeeListState>(
      'shows loading, then the list',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees])),
      act: (cubit) => cubit.getEmployees(),
      expect: () => [
        const EmployeeListLoading(),
        EmployeeListSuccess(employees: sampleEmployees),
      ],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'shows loading, then the failure',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([error])),
      act: (cubit) => cubit.getEmployees(),
      expect: () => [
        const EmployeeListLoading(),
        EmployeeListFailure(error: error),
      ],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'Retry after a failure loads the list',
      build: () =>
          EmployeeListCubit(repo: FakeEmployeeRepo([error, sampleEmployees])),
      act: (cubit) async {
        await cubit.getEmployees();
        await cubit.getEmployees();
      },
      expect: () => [
        const EmployeeListLoading(),
        EmployeeListFailure(error: error),
        const EmployeeListLoading(),
        EmployeeListSuccess(employees: sampleEmployees),
      ],
    );
  });

  group('refresh', () {
    final updated = [employee(id: 1, name: 'Asha Rao', yearsOfService: 8)];

    blocTest<EmployeeListCubit, EmployeeListState>(
      'swaps in the new list without showing loading',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([updated])),
      seed: () => EmployeeListSuccess(employees: sampleEmployees),
      act: (cubit) async => expect(await cubit.refresh(), isNull),
      expect: () => [EmployeeListSuccess(employees: updated)],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'keeps the current list on failure and returns the error',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([error])),
      seed: () => EmployeeListSuccess(employees: sampleEmployees),
      act: (cubit) async => expect(await cubit.refresh(), error),
      expect: () => <EmployeeListState>[],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'with nothing loaded yet does a normal load',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees])),
      seed: () => EmployeeListFailure(error: error),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const EmployeeListLoading(),
        EmployeeListSuccess(employees: sampleEmployees),
      ],
    );
  });

  test(
    'Success counts active and highlighted employees from the API fields',
    () {
      final state = EmployeeListSuccess(employees: sampleEmployees);

      expect(state.activeCount, 2);
      expect(state.highlightedCount, 1);
    },
  );
}
