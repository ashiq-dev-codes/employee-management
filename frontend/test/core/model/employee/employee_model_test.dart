import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The exact shape of one item in GET /api/employees (spec §4).
  final apiJson = <String, dynamic>{
    'id': 1,
    'employee_code': 'EMP-0001',
    'name': 'Asha Rao',
    'email': 'asha.rao@example.com',
    'designation': 'Engineering Manager',
    'department': 'Engineering',
    'joining_date': '2019-08-09',
    'is_active': true,
    'years_of_service': 7,
    'is_highlighted': true,
  };

  test('reads every field of the API shape', () {
    final model = EmployeeModel.fromJson(apiJson);

    expect(model.id, 1);
    expect(model.employeeCode, 'EMP-0001');
    expect(model.name, 'Asha Rao');
    expect(model.email, 'asha.rao@example.com');
    expect(model.designation, 'Engineering Manager');
    expect(model.department, 'Engineering');
    expect(model.joiningDate, DateTime(2019, 8, 9));
    expect(model.isActive, isTrue);
    expect(model.yearsOfService, 7);
    expect(model.isHighlighted, isTrue);
  });

  test('converts loosely typed values instead of crashing', () {
    final model = EmployeeModel.fromJson({
      ...apiJson,
      'id': '1',
      'years_of_service': '7',
      'is_active': 1,
      'is_highlighted': 0,
    });

    expect(model.id, 1);
    expect(model.yearsOfService, 7);
    expect(model.isActive, isTrue);
    expect(model.isHighlighted, isFalse);
  });

  test('missing or broken values never crash and never turn a card green', () {
    final model = EmployeeModel.fromJson({
      'id': 9,
      'joining_date': 'not a date',
      'is_highlighted': 'maybe',
    });

    expect(model.name, isNull);
    expect(model.joiningDate, isNull);
    expect(model.isActive, isFalse);
    expect(model.yearsOfService, 0);
    expect(model.isHighlighted, isFalse);
  });

  test('the code constructor uses the same keys as the API', () {
    final built = EmployeeModel(
      id: 1,
      employeeCode: 'EMP-0001',
      name: 'Asha Rao',
      email: 'asha.rao@example.com',
      designation: 'Engineering Manager',
      department: 'Engineering',
      joiningDate: DateTime(2019, 8, 9),
      isActive: true,
      yearsOfService: 7,
      isHighlighted: true,
    );
    final parsed = EmployeeModel.fromJson(apiJson);

    expect(built.json.keys, unorderedEquals(apiJson.keys));
    expect(built.joiningDate, parsed.joiningDate);
    expect(built.name, parsed.name);
    expect(built.isHighlighted, parsed.isHighlighted);
  });

  test('two models are equal only when all their data matches', () {
    final a = EmployeeModel.fromJson(apiJson);

    expect(a, EmployeeModel.fromJson({...apiJson}));
    expect(a, isNot(EmployeeModel.fromJson({...apiJson, 'name': 'Asha R.'})));
  });
}
