import 'dart:async';

/// The token of the signed-in admin, in memory, for [AuthInterceptor] to send.
/// One instance for the whole app.
class AuthSession {
  String? token;

  final _expired = StreamController<void>.broadcast();

  /// Fires once each time the server rejects the token.
  Stream<void> get expired => _expired.stream;

  /// Forgets the token and tells listeners. A second 401 for the same token
  /// (several requests in flight) does nothing.
  void expire() {
    if (token == null) return;
    token = null;
    _expired.add(null);
  }
}
