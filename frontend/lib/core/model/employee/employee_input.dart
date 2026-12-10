import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';

/// The six fields an admin fills in to add or edit an employee: the body of
/// `POST` / `PUT /api/employees` (spec §4). Value equality tells the form
/// whether anything changed.
final class EmployeeInput with CorextraDataClass {
  const EmployeeInput({
    required this.name,
    required this.email,
    required this.designation,
    required this.department,
    required this.joiningDate,
    required this.isActive,
  });

  /// An existing employee's values, to start the edit form from.
  factory EmployeeInput.fromEmployee(EmployeeModel employee) => EmployeeInput(
    name: employee.name ?? '',
    email: employee.email ?? '',
    designation: employee.designation ?? '',
    department: employee.department ?? '',
    joiningDate: employee.joiningDate,
    isActive: employee.isActive,
  );

  final String name;
  final String email;
  final String designation;
  final String department;
  final DateTime? joiningDate;
  final bool isActive;

  /// Trimmed, with the email lower-cased and the date as `YYYY-MM-DD`.
  Map<String, Object?> toJson() => {
    'name': name.trim(),
    'email': email.trim().toLowerCase(),
    'designation': designation.trim(),
    'department': department.trim(),
    'joining_date': joiningDate == null ? null : _isoDate(joiningDate!),
    'is_active': isActive,
  };

  @override
  Map<String, Object?> get fields => toJson();

  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
