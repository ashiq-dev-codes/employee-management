import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';

/// How an employee's fields read on screen, shared by the row, the tile and the details.
extension EmployeeDisplayExtension on EmployeeModel {
  String get displayName => name ?? '-';

  /// Up to two initials for the avatar: "Asha Rao" → "AR".
  String get initials => (name ?? '')
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0].toUpperCase())
      .join();

  /// "Engineering Manager · Engineering", leaving out whichever is missing.
  String get roleLine => [designation, department].nonNulls.join(' · ');

  bool get hasNotStarted => joiningDate?.isAfter(DateTime.now()) ?? false;

  /// "9 Aug 2019".
  String? get joiningDateText =>
      joiningDate.formatDate(outputFormat: 'd MMM yyyy');

  /// "Joined 9 Aug 2019", or "Starts 9 Jan 2027" for someone who hasn't started yet.
  String? get joinedLabel => switch (joiningDateText) {
    null => null,
    final date => hasNotStarted ? 'Starts $date' : 'Joined $date',
  };

  /// "1 year", "7 years".
  String get serviceLabel =>
      yearsOfService == 1 ? '1 year' : '$yearsOfService years';

  /// Everything a screen reader says for one employee, in reading order.
  String get semanticsLabel => [
    displayName,
    roleLine,
    ?joinedLabel,
    '$serviceLabel of service',
    isActive ? 'Active' : 'Inactive',
    if (isHighlighted) 'Long-service highlight',
  ].join('. ');
}
