import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/core/enum/employee/employee_filter.dart';
import 'package:employee_management/core/enum/employee/employee_sort.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/core/model/employee/employee_page_model.dart';
import 'package:employee_management/feature/employee/domain/param/employee_query_param.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_list/employee_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/employee_fixtures.dart';

/// A repo whose list answers the test releases one by one, in any order.
class _ControlledRepo extends FakeEmployeeRepo {
  _ControlledRepo() : super(const []);

  final answers = <Completer<EmployeePageModel>>[];

  @override
  Future<EmployeePageModel> getEmployees({
    required EmployeeQueryParam param,
    required int page,
    required int perPage,
  }) {
    requests.add((param: param, page: page, perPage: perPage));
    final answer = Completer<EmployeePageModel>();
    answers.add(answer);
    return answer.future;
  }
}

/// A loaded list, as the cubit would emit it.
EmployeeListSuccess loaded(
  List<EmployeeModel> employees, {
  EmployeeQueryParam query = const EmployeeQueryParam(),
  int page = 1,
  int lastPage = 1,
  int? total,
}) => EmployeeListSuccess(
  query: query,
  employees: employees,
  page: page,
  lastPage: lastPage,
  total: total ?? employees.length,
);

void main() {
  final error = Exception('server down');
  const all = EmployeeQueryParam();
  const inactive = EmployeeQueryParam(filter: EmployeeFilter.inactive);

  // Page 1 of 2 (the first two samples) and page 2 (the third).
  final firstPage = EmployeePageModel(
    employees: sampleEmployees.take(2).toList(),
    lastPage: 2,
    total: 3,
  );
  final secondPage = EmployeePageModel(
    employees: [sampleEmployees[2]],
    currentPage: 2,
    lastPage: 2,
    total: 3,
  );

  test('starts in Initial, with the default query', () {
    final cubit = EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees]));

    expect(cubit.state, const EmployeeListInitial());
    expect(cubit.query, all);
  });

  group('getEmployees', () {
    late FakeEmployeeRepo repo;

    blocTest<EmployeeListCubit, EmployeeListState>(
      'shows loading, then page 1, asking for 20 at a time',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([firstPage])),
      act: (cubit) => cubit.getEmployees(),
      expect: () => [
        const EmployeeListLoading(query: all),
        loaded(firstPage.employees, lastPage: 2, total: 3),
      ],
      verify: (_) => expect(repo.requests.single, (
        param: all,
        page: 1,
        perPage: EmployeeListCubit.perPage,
      )),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'shows loading, then the failure',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([error])),
      act: (cubit) => cubit.getEmployees(),
      expect: () => [
        const EmployeeListLoading(query: all),
        EmployeeListFailure(query: all, error: error),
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
        const EmployeeListLoading(query: all),
        EmployeeListFailure(query: all, error: error),
        const EmployeeListLoading(query: all),
        loaded(sampleEmployees),
      ],
    );
  });

  group('loadMore', () {
    late FakeEmployeeRepo repo;

    blocTest<EmployeeListCubit, EmployeeListState>(
      'adds the next page to the end, with the same query',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([secondPage])),
      seed: () => loaded(firstPage.employees, query: inactive, lastPage: 2),
      act: (cubit) async => expect(await cubit.loadMore(), isNull),
      expect: () => [
        loaded(sampleEmployees, query: inactive, page: 2, lastPage: 2),
      ],
      verify: (_) {
        expect(repo.requests.single.param, inactive);
        expect(repo.requests.single.page, 2);
      },
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'asks for nothing after the last page',
      build: () => EmployeeListCubit(repo: repo = FakeEmployeeRepo([error])),
      seed: () => loaded(sampleEmployees),
      act: (cubit) async => expect(await cubit.loadMore(), isNull),
      expect: () => <EmployeeListState>[],
      verify: (_) => expect(repo.calls, 0),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'asks for nothing before page 1 has loaded',
      build: () => EmployeeListCubit(repo: repo = FakeEmployeeRepo([error])),
      seed: () => EmployeeListFailure(query: all, error: error),
      act: (cubit) => cubit.loadMore(),
      expect: () => <EmployeeListState>[],
      verify: (_) => expect(repo.calls, 0),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'skips anyone already shown (the data shifted between pages)',
      build: () => EmployeeListCubit(
        repo: FakeEmployeeRepo([
          EmployeePageModel(
            employees: [sampleEmployees[1], sampleEmployees[2]],
            currentPage: 2,
            lastPage: 2,
            total: 3,
          ),
        ]),
      ),
      seed: () => loaded(firstPage.employees, lastPage: 2),
      act: (cubit) => cubit.loadMore(),
      expect: () => [loaded(sampleEmployees, page: 2, lastPage: 2)],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'a failure keeps the list and returns the error for Retry',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([error])),
      seed: () => loaded(firstPage.employees, lastPage: 2),
      act: (cubit) async => expect(await cubit.loadMore(), error),
      expect: () => <EmployeeListState>[],
    );

    test('a page that arrives after the query changed is dropped', () async {
      final repo = _ControlledRepo();
      final cubit = EmployeeListCubit(repo: repo);
      unawaited(cubit.getEmployees());
      repo.answers[0].complete(firstPage);
      await Future<void>.delayed(Duration.zero);

      final more = cubit.loadMore();
      unawaited(cubit.setFilter(EmployeeFilter.inactive));
      repo.answers[1].complete(secondPage); // page 2 of the old query
      await more;

      expect(cubit.state, const EmployeeListLoading(query: inactive));
      await cubit.close();
    });
  });

  group('query', () {
    late FakeEmployeeRepo repo;

    blocTest<EmployeeListCubit, EmployeeListState>(
      'a filter chip asks the server for page 1 of that filter',
      build: () => EmployeeListCubit(
        repo: repo = FakeEmployeeRepo([
          [sampleEmployees[2]],
        ]),
      ),
      seed: () => loaded(sampleEmployees, page: 2, lastPage: 2),
      act: (cubit) => cubit.setFilter(EmployeeFilter.inactive),
      expect: () => [
        const EmployeeListLoading(query: inactive),
        loaded([sampleEmployees[2]], query: inactive),
      ],
      verify: (_) {
        expect(repo.requests.single.param, inactive);
        expect(repo.requests.single.page, 1);
      },
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'the sort keeps the filter and asks for page 1',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([sampleEmployees])),
      seed: () => loaded(sampleEmployees, query: inactive),
      act: (cubit) => cubit.setSort(EmployeeSort.newest),
      expect: () => [
        EmployeeListLoading(
          query: inactive.copyWith(sort: EmployeeSort.newest),
        ),
        loaded(
          sampleEmployees,
          query: inactive.copyWith(sort: EmployeeSort.newest),
        ),
      ],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'search waits for a pause in typing, then sends the trimmed text once',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([sampleEmployees])),
      seed: () => loaded(sampleEmployees),
      act: (cubit) {
        cubit
          ..search('as')
          ..search('asha ');
      },
      wait: EmployeeListCubit.searchDelay * 2,
      expect: () => [
        const EmployeeListLoading(query: EmployeeQueryParam(search: 'asha')),
        loaded(
          sampleEmployees,
          query: const EmployeeQueryParam(search: 'asha'),
        ),
      ],
      verify: (_) => expect(repo.requests.single.param.search, 'asha'),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'a search that only adds spaces asks nothing',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([sampleEmployees])),
      seed: () =>
          loaded(sampleEmployees, query: const EmployeeQueryParam(search: 'a')),
      act: (cubit) => cubit.search('a  '),
      wait: EmployeeListCubit.searchDelay * 2,
      expect: () => <EmployeeListState>[],
      verify: (_) => expect(repo.calls, 0),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'a chip tapped mid-typing takes the typed text with it',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([sampleEmployees])),
      seed: () => loaded(sampleEmployees),
      act: (cubit) {
        cubit
          ..search('meera')
          ..setFilter(EmployeeFilter.inactive);
      },
      wait: EmployeeListCubit.searchDelay * 2,
      expect: () => [
        EmployeeListLoading(query: inactive.copyWith(search: 'meera')),
        loaded(sampleEmployees, query: inactive.copyWith(search: 'meera')),
      ],
      verify: (_) => expect(repo.calls, 1),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'clear shows everyone again and keeps the sort',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([sampleEmployees])),
      seed: () => loaded(
        const [],
        query: const EmployeeQueryParam(
          search: 'zzz',
          filter: EmployeeFilter.active,
          sort: EmployeeSort.newest,
        ),
      ),
      act: (cubit) => cubit.clear(),
      expect: () => [
        const EmployeeListLoading(
          query: EmployeeQueryParam(sort: EmployeeSort.newest),
        ),
        loaded(
          sampleEmployees,
          query: const EmployeeQueryParam(sort: EmployeeSort.newest),
        ),
      ],
    );

    test('an older answer that arrives late is ignored', () async {
      final repo = _ControlledRepo();
      final cubit = EmployeeListCubit(repo: repo);

      unawaited(cubit.getEmployees());
      unawaited(cubit.setFilter(EmployeeFilter.inactive));
      repo.answers[1].complete(
        EmployeePageModel(employees: [sampleEmployees[2]]),
      );
      await Future<void>.delayed(Duration.zero);
      repo.answers[0].complete(EmployeePageModel(employees: sampleEmployees));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, loaded([sampleEmployees[2]], query: inactive));
      await cubit.close();
    });
  });

  group('refresh', () {
    final updated = [employee(id: 1, name: 'Asha Rao', yearsOfService: 8)];
    late FakeEmployeeRepo repo;

    blocTest<EmployeeListCubit, EmployeeListState>(
      'swaps in page 1 of the same query without showing loading',
      build: () => EmployeeListCubit(repo: repo = FakeEmployeeRepo([updated])),
      seed: () =>
          loaded(sampleEmployees, query: inactive, page: 2, lastPage: 2),
      act: (cubit) async => expect(await cubit.refresh(), isNull),
      expect: () => [loaded(updated, query: inactive)],
      verify: (_) {
        expect(repo.requests.single.param, inactive);
        expect(repo.requests.single.page, 1);
      },
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'keeps the current list on failure and returns the error',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([error])),
      seed: () => loaded(sampleEmployees),
      act: (cubit) async => expect(await cubit.refresh(), error),
      expect: () => <EmployeeListState>[],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'with nothing loaded yet does a normal load',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees])),
      seed: () => EmployeeListFailure(query: all, error: error),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const EmployeeListLoading(query: all),
        loaded(sampleEmployees),
      ],
    );
  });

  group('upsert', () {
    final edited = employee(id: 2, name: 'Rahul Menon', designation: 'Lead');

    blocTest<EmployeeListCubit, EmployeeListState>(
      "replaces the edited employee in place with the server's copy",
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees])),
      seed: () => loaded(sampleEmployees, total: 30, lastPage: 2),
      act: (cubit) => cubit.upsert(edited),
      expect: () => [
        loaded(
          [sampleEmployees[0], edited, sampleEmployees[2]],
          total: 30,
          lastPage: 2,
        ),
      ],
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'does nothing before the list has loaded',
      build: () => EmployeeListCubit(repo: FakeEmployeeRepo([sampleEmployees])),
      act: (cubit) => cubit.upsert(edited),
      expect: () => <EmployeeListState>[],
    );
  });

  group('delete', () {
    late FakeEmployeeRepo repo;

    blocTest<EmployeeListCubit, EmployeeListState>(
      'deletes on the server, then drops the row and one from the total',
      build: () =>
          EmployeeListCubit(repo: repo = FakeEmployeeRepo([sampleEmployees])),
      seed: () => loaded(sampleEmployees, total: 30, lastPage: 2),
      act: (cubit) async =>
          expect(await cubit.delete(sampleEmployees[0]), isNull),
      expect: () => [
        loaded(sampleEmployees.skip(1).toList(), total: 29, lastPage: 2),
      ],
      verify: (_) => expect(repo.deleted, [1]),
    );

    blocTest<EmployeeListCubit, EmployeeListState>(
      'a failure keeps the row and returns the error',
      build: () => EmployeeListCubit(
        repo: FakeEmployeeRepo([sampleEmployees], writeError: error),
      ),
      seed: () => loaded(sampleEmployees),
      act: (cubit) async =>
          expect(await cubit.delete(sampleEmployees[0]), error),
      expect: () => <EmployeeListState>[],
    );
  });
}
