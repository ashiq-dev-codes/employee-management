import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/employee_fixtures.dart';

void main() {
  group('EmployeeFilterCubit', () {
    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'keeps the search when the filter changes, and the filter when searching',
      build: EmployeeFilterCubit.new,
      act: (cubit) => cubit
        ..search('eng')
        ..setFilter(EmployeeFilter.active),
      expect: () => const [
        EmployeeFilterState(query: 'eng'),
        EmployeeFilterState(filter: EmployeeFilter.active, query: 'eng'),
      ],
    );

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'clear resets both',
      build: EmployeeFilterCubit.new,
      seed: () => const EmployeeFilterState(
        filter: EmployeeFilter.inactive,
        query: 'x',
      ),
      act: (cubit) => cubit.clear(),
      expect: () => const [EmployeeFilterState()],
    );
  });

  group('EmployeeFilterState.apply', () {
    List<String?> names(EmployeeFilterState state) =>
        state.apply(sampleEmployees).map((e) => e.name).toList();

    test('each filter keeps the matching employees, in order', () {
      expect(names(const EmployeeFilterState()), [
        'Asha Rao',
        'Rahul Menon',
        'Meera Iyer',
      ]);
      expect(
        names(const EmployeeFilterState(filter: EmployeeFilter.longService)),
        ['Asha Rao'],
      );
      expect(names(const EmployeeFilterState(filter: EmployeeFilter.active)), [
        'Asha Rao',
        'Rahul Menon',
      ]);
      expect(
        names(const EmployeeFilterState(filter: EmployeeFilter.inactive)),
        ['Meera Iyer'],
      );
    });

    test('search matches name, designation or department, ignoring case and spaces', () {
      expect(names(const EmployeeFilterState(query: '  RAHUL ')), [
        'Rahul Menon',
      ]);
      expect(names(const EmployeeFilterState(query: 'recruit')), [
        'Meera Iyer',
      ]);
      expect(names(const EmployeeFilterState(query: 'engineering')), [
        'Asha Rao',
        'Rahul Menon',
      ]);
    });

    test('filter and search combine', () {
      expect(
        names(
          const EmployeeFilterState(
            filter: EmployeeFilter.longService,
            query: 'rahul',
          ),
        ),
        isEmpty,
      );
    });

    test('isFiltering is false only for All with an empty search', () {
      expect(const EmployeeFilterState().isFiltering, isFalse);
      expect(const EmployeeFilterState(query: '   ').isFiltering, isFalse);
      expect(const EmployeeFilterState(query: 'a').isFiltering, isTrue);
      expect(
        const EmployeeFilterState(filter: EmployeeFilter.active).isFiltering,
        isTrue,
      );
    });
  });
}
