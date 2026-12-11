import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/extension/employee_display_extension.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/employee_fixtures.dart';

void main() {
  test('initials: up to two, upper-cased, extra spaces ignored', () {
    expect(employee(name: 'Asha Rao').initials, 'AR');
    expect(employee(name: 'mary  ann lee').initials, 'MA');
    expect(employee(name: 'Madonna').initials, 'M');
    expect(EmployeeModel().initials, '');
  });

  test('a missing name shows a dash', () {
    expect(EmployeeModel().displayName, '-');
  });

  test('role line leaves out whichever part is missing', () {
    expect(employee().roleLine, 'Engineering Manager · Engineering');
    expect(EmployeeModel(designation: 'Recruiter').roleLine, 'Recruiter');
    expect(EmployeeModel().roleLine, '');
  });

  test('joined in the past reads "Joined", in the future "Starts"', () {
    final future = DateTime.now().add(const Duration(days: 40));

    expect(
      employee(joiningDate: DateTime(2019, 8, 9)).joinedLabel,
      'Joined 9 Aug 2019',
    );
    expect(employee(joiningDate: future).joinedLabel, startsWith('Starts '));
    expect(EmployeeModel().joinedLabel, isNull);
  });

  test('service reads "1 year" or "N years"', () {
    expect(employee(yearsOfService: 0).serviceLabel, '0 years');
    expect(employee(yearsOfService: 1).serviceLabel, '1 year');
    expect(employee(yearsOfService: 7).serviceLabel, '7 years');
  });

  test('the screen-reader label says everything a sighted user sees', () {
    expect(
      employee().semanticsLabel,
      'Asha Rao. Engineering Manager · Engineering. Joined 9 Aug 2019. '
      '7 years of service. Active. Long-service highlight',
    );
    expect(
      employee(isActive: false, isHighlighted: false).semanticsLabel,
      endsWith('7 years of service. Inactive'),
    );
  });
}
