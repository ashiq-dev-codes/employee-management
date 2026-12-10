import 'package:corextra/corextra.dart';

/// A signed-in user from `/api/auth/*` (spec §4): `{id, name, email, role}`.
class UserModel with CorextraJsonModel {
  UserModel.fromJson(this.json);

  /// Builds a model in code (tests), with the same keys as the API.
  UserModel({int? id, String? name, String? email, String? role})
    : json = {'id': id, 'name': name, 'email': email, 'role': role};

  @override
  final Map<String, dynamic> json;

  int? get id => read('id');
  String? get name => read('name');
  String? get email => read('email');
  String? get role => read('role');

  /// The name to greet and show, never empty.
  String get displayName {
    final value = name?.trim() ?? '';
    return value.isEmpty ? (email ?? 'Admin') : value;
  }
}
