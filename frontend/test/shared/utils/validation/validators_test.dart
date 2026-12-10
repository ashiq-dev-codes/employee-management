import 'package:employee_management/shared/utils/validation/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('email', () {
    expect(Validators.email(' '), 'Enter an email address.');
    expect(Validators.email('asha@'), 'Enter a valid email address.');
    expect(Validators.email(' asha@example.com '), isNull);
  });

  test('name is 2 to 100 characters once trimmed', () {
    expect(Validators.name(''), 'Enter a name.');
    expect(Validators.name(' A '), contains('between 2 and 100'));
    expect(Validators.name('A' * 101), contains('between 2 and 100'));
    expect(Validators.name('Al'), isNull);
  });

  test('text is required and at most 100 characters', () {
    expect(Validators.text('', 'Enter a department.'), 'Enter a department.');
    expect(Validators.text('x' * 101, 'Enter a department.'), isNotNull);
    expect(Validators.text('People', 'Enter a department.'), isNull);
  });
}
