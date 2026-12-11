import 'package:flutter/foundation.dart';

/// The sign-in request body.
class LogInParam {
  const LogInParam({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
    'email': email.trim().toLowerCase(),
    'password': password,
    'device_name': _deviceName,
  };

  // Names the token on the server, so an admin can tell their sessions apart.
  static String get _deviceName {
    if (kIsWeb) return 'Web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.android => 'Android',
      TargetPlatform.macOS => 'macOS',
      final platform => platform.name,
    };
  }
}
