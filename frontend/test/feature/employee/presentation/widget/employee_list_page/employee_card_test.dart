import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_card.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/employee_fixtures.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, EmployeeModel model) {
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          // The same row the grid uses, so the card gets the same constraints as in the app.
          body: AdaptiveRow(
            columns: 1,
            children: [EmployeeCard(employee: model)],
          ),
        ),
      ),
    );
  }

  Border cardBorder(WidgetTester tester) {
    // The card's own container is the outermost one (CircleAvatar has its own inside).
    final container = tester.widget<AnimatedContainer>(
      find
          .descendant(
            of: find.byType(EmployeeCard),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    return (container.decoration! as BoxDecoration).border! as Border;
  }

  testWidgets(
    'a highlighted employee gets the badge, the green border and says so to screen readers',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpCard(tester, employee(isHighlighted: true));

      expect(find.text('5+ yrs'), findsOneWidget);
      expect(cardBorder(tester).top.color, HighlightColors.light.accent);
      expect(
        find.bySemanticsLabel(RegExp('Long-service highlight')),
        findsOneWidget,
      );
      semantics.dispose();
    },
  );

  testWidgets('a normal employee has no badge and no green', (tester) async {
    await pumpCard(tester, employee(yearsOfService: 5, isHighlighted: false));

    expect(find.text('5+ yrs'), findsNothing);
    expect(cardBorder(tester).top.color, isNot(HighlightColors.light.accent));
  });

  testWidgets('shows the details the spec lists', (tester) async {
    await pumpCard(tester, employee(isActive: false, isHighlighted: false));

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Engineering Manager'), findsOneWidget);
    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text('Joined 9 Aug 2019'), findsOneWidget);
    expect(find.text('7 years'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('AR'), findsOneWidget);
  });
}
