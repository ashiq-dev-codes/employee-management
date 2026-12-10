/// Form checks shared by every screen, with the messages of spec §4, so the
/// app and the API word a problem the same way.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// [message] when [value] is empty or only spaces.
  static String? required(String? value, String message) =>
      (value ?? '').trim().isEmpty ? message : null;

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter an email address.';
    if (text.length > 255 || !_email.hasMatch(text)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  /// Required, and at most [max] characters once trimmed.
  static String? text(String? value, String emptyMessage, {int max = 100}) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return emptyMessage;
    if (text.length > max) return 'Use at most $max characters.';
    return null;
  }

  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Enter a name.';
    if (text.length < 2 || text.length > 100) {
      return 'The name must be between 2 and 100 characters.';
    }
    return null;
  }
}
