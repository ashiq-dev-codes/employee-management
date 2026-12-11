import 'package:bloc_test/bloc_test.dart';
import 'package:employee_management/core/model/employee/employee_summary_model.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_summary/employee_summary_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../helpers/employee_fixtures.dart';

void main() {
  final error = Exception('server down');
  final updated = EmployeeSummaryModel(total: 4, active: 3, longService: 2);

  EmployeeSummaryCubit cubitWith(List<Object> summaries) =>
      EmployeeSummaryCubit(
        repo: FakeEmployeeRepo(const [], summaries: summaries),
      );

  test('starts in Initial, with no summary', () {
    final cubit = cubitWith([sampleSummary]);

    expect(cubit.state, const EmployeeSummaryInitial());
    expect(cubit.summary, isNull);
  });

  group('getSummary', () {
    blocTest<EmployeeSummaryCubit, EmployeeSummaryState>(
      'shows loading, then the summary',
      build: () => cubitWith([sampleSummary]),
      act: (cubit) => cubit.getSummary(),
      expect: () => [
        const EmployeeSummaryLoading(),
        EmployeeSummaryLoaded(summary: sampleSummary),
      ],
      verify: (cubit) => expect(cubit.summary, sampleSummary),
    );

    blocTest<EmployeeSummaryCubit, EmployeeSummaryState>(
      'shows loading, then the failure; Retry loads it',
      build: () => cubitWith([error, sampleSummary]),
      act: (cubit) async {
        await cubit.getSummary();
        await cubit.getSummary();
      },
      expect: () => [
        const EmployeeSummaryLoading(),
        EmployeeSummaryFailure(error: error),
        const EmployeeSummaryLoading(),
        EmployeeSummaryLoaded(summary: sampleSummary),
      ],
    );
  });

  group('refresh', () {
    blocTest<EmployeeSummaryCubit, EmployeeSummaryState>(
      'swaps in the new numbers without showing loading',
      build: () => cubitWith([updated]),
      seed: () => EmployeeSummaryLoaded(summary: sampleSummary),
      act: (cubit) async => expect(await cubit.refresh(), isNull),
      expect: () => [EmployeeSummaryLoaded(summary: updated)],
    );

    blocTest<EmployeeSummaryCubit, EmployeeSummaryState>(
      'keeps the current numbers on failure and returns the error',
      build: () => cubitWith([error]),
      seed: () => EmployeeSummaryLoaded(summary: sampleSummary),
      act: (cubit) async => expect(await cubit.refresh(), error),
      expect: () => <EmployeeSummaryState>[],
    );

    blocTest<EmployeeSummaryCubit, EmployeeSummaryState>(
      'with nothing loaded yet does a normal load',
      build: () => cubitWith([sampleSummary]),
      seed: () => EmployeeSummaryFailure(error: error),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        const EmployeeSummaryLoading(),
        EmployeeSummaryLoaded(summary: sampleSummary),
      ],
    );
  });
}
