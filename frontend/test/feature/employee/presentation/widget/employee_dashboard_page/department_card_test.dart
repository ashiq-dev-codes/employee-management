import 'package:employee_management/feature/employee/presentation/widget/employee_dashboard_page/department_card.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/employee_fixtures.dart';

void main() {
  testWidgets("one visible bar per department, in the server's order", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: DepartmentCard(departments: sampleSummary.departments),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final engineering = tester.getTopLeft(find.text('Engineering'));
    final people = tester.getTopLeft(find.text('People'));
    expect(engineering.dy, lessThan(people.dy));

    // Each bar's filled parts (total and long service) are as tall as the track.
    final fills = find.byType(FractionallySizedBox);
    expect(fills, findsNWidgets(4));
    for (final fill in fills.evaluate()) {
      expect(tester.getSize(find.byWidget(fill.widget)).height, 8);
    }
  });

  testWidgets('no departments says so', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: DepartmentCard(departments: [])),
      ),
    );

    expect(find.text('No employees yet.'), findsOneWidget);
  });
}
