import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_filter/employee_filter_cubit.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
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
      'clear resets the filter and search but keeps the sort',
      build: EmployeeFilterCubit.new,
      seed: () => const EmployeeFilterState(
        filter: EmployeeFilter.inactive,
        query: 'x',
        sort: EmployeeSort.newest,
      ),
      act: (cubit) => cubit.clear(),
      expect: () => const [EmployeeFilterState(sort: EmployeeSort.newest)],
    );

    blocTest<EmployeeFilterCubit, EmployeeFilterState>(
      'changing the sort keeps the filter and search',
      build: EmployeeFilterCubit.new,
      seed: () => const EmployeeFilterState(
        filter: EmployeeFilter.active,
        query: 'eng',
      ),
      act: (cubit) => cubit.setSort(EmployeeSort.longestService),
      expect: () => const [
        EmployeeFilterState(
          filter: EmployeeFilter.active,
          query: 'eng',
          sort: EmployeeSort.longestService,
        ),
      ],
    );
  });

  group('EmployeeFilterState.apply', () {
    List<String?> names(EmployeeFilterState state) =>
        state.apply(sampleEmployees).map((e) => e.name).toList();

    test('each filter keeps the matching employees, sorted by name', () {
      expect(names(const EmployeeFilterState()), [
        'Asha Rao',
        'Meera Iyer',
        'Rahul Menon',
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

    test('sorts by name, longest service or newest first', () {
      expect(
        names(const EmployeeFilterState(sort: EmployeeSort.longestService)),
        ['Meera Iyer', 'Asha Rao', 'Rahul Menon'],
      );
      expect(names(const EmployeeFilterState(sort: EmployeeSort.newest)), [
        'Rahul Menon',
        'Asha Rao',
        'Meera Iyer',
      ]);
    });

    test('a missing joining date sorts last either way', () {
      final undated = EmployeeModel.fromJson(const {'id': 9, 'name': 'Aaron'});
      for (final sort in [EmployeeSort.longestService, EmployeeSort.newest]) {
        final sorted = EmployeeFilterState(sort: sort)
            .apply([undated, ...sampleEmployees]);
        expect(sorted.last.name, 'Aaron');
      }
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
