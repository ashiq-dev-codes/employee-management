import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_surface.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_table_row.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_list_page/employee_tile.dart';
import 'package:employee_management/shared/theme/app_theme.dart';
import 'package:employee_management/shared/theme/highlight_colors.dart';
import 'package:employee_management/shared/widgets/responsive/adaptive_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../helpers/employee_fixtures.dart';

/// Builds one way of drawing an employee: the tile (phones, tablets) or the table row (wide screens).
typedef _Build = Widget Function(EmployeeModel employee, VoidCallback onTap);

void main() {
  final layouts = <String, _Build>{
    'tile': (e, onTap) => EmployeeTile(employee: e, onTap: onTap),
    'table row': (e, onTap) => EmployeeTableRow(employee: e, onTap: onTap),
  };

  Future<void> pump(WidgetTester tester, Widget child) {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        // The same row the tile grid uses, so constraints match the app.
        home: Scaffold(body: AdaptiveRow(columns: 1, children: [child])),
      ),
    );
  }

  Color borderColor(WidgetTester tester) {
    // The surface's own container is the outermost one (the avatar has its own inside).
    final container = tester.widget<AnimatedContainer>(
      find
          .descendant(
            of: find.byType(EmployeeSurface),
            matching: find.byType(AnimatedContainer),
          )
          .first,
    );
    return ((container.decoration! as BoxDecoration).border! as Border)
        .top
        .color;
  }

  for (final MapEntry(key: name, value: build) in layouts.entries) {
    group(name, () {
      testWidgets(
        'a highlighted employee gets the badge and the green border, and says so to screen readers',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await pump(tester, build(employee(isHighlighted: true), () {}));

          expect(find.text('5+ yrs'), findsOneWidget);
          expect(borderColor(tester), HighlightColors.light.accent);
          expect(
            find.bySemanticsLabel(RegExp('Long-service highlight')),
            findsOneWidget,
          );
          semantics.dispose();
        },
      );

      testWidgets(
        'an active employee who is not highlighted gets no badge and no green',
        (tester) async {
          await pump(
            tester,
            build(employee(yearsOfService: 5, isHighlighted: false), () {}),
          );

          expect(find.text('5+ yrs'), findsNothing);
          expect(borderColor(tester), isNot(HighlightColors.light.accent));
        },
      );

      testWidgets('tapping it opens the details', (tester) async {
        var taps = 0;
        await pump(tester, build(employee(), () => taps++));

        await tester.tap(find.text('Asha Rao'));
        expect(taps, 1);
      });
    });
  }

  testWidgets('the tile shows the details the spec lists', (tester) async {
    await pump(
      tester,
      EmployeeTile(
        employee: employee(isActive: false, isHighlighted: false),
        onTap: () {},
      ),
    );

    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Engineering Manager · Engineering'), findsOneWidget);
    expect(find.text('Joined 9 Aug 2019'), findsOneWidget);
    expect(find.text('7 years'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expect(find.text('AR'), findsOneWidget);
  });

  testWidgets('the table row shows one value per column', (tester) async {
    await pump(tester, EmployeeTableRow(employee: employee(), onTap: () {}));

    expect(find.text('asha.rao@example.com'), findsOneWidget);
    expect(find.text('Engineering Manager'), findsOneWidget);
    expect(find.text('Engineering'), findsOneWidget);
    expect(find.text('9 Aug 2019'), findsOneWidget);
    expect(find.text('7 years'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
  });
}
