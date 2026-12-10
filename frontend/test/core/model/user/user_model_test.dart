import 'package:employee_management/core/model/user/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the spec §4 user shape', () {
    final user = UserModel.fromJson({
      'id': '1',
      'name': 'Admin',
      'email': 'admin@example.com',
      'role': 'admin',
    });

    expect(user.id, 1);
    expect(user.displayName, 'Admin');
    expect(user.role, 'admin');
  });

  test('a missing name falls back to the email, then to "Admin"', () {
    expect(UserModel(email: 'a@b.co', name: ' ').displayName, 'a@b.co');
    expect(UserModel.fromJson({}).displayName, 'Admin');
  });
}
