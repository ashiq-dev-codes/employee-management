import 'package:corextra/corextra.dart';

/// One employee from `GET /api/employees` (spec §4). corextra reads each typed
/// getter from [json]; a missing or wrong value reads as null instead of crashing.
class EmployeeModel with CorextraJsonModel {
  EmployeeModel.fromJson(this.json);

  /// Builds a model in code (tests and previews), with the same keys as the API.
  EmployeeModel({
    int? id,
    String? employeeCode,
    String? name,
    String? email,
    String? designation,
    String? department,
    DateTime? joiningDate,
    bool? isActive,
    int? yearsOfService,
    bool? isHighlighted,
  }) : json = {
         'id': id,
         'employee_code': employeeCode,
         'name': name,
         'email': email,
         'designation': designation,
         'department': department,
         'joining_date': joiningDate?.toIso8601String(),
         'is_active': isActive,
         'years_of_service': yearsOfService,
         'is_highlighted': isHighlighted,
       };

  @override
  final Map<String, dynamic> json;

  int? get id => read('id');
  String? get employeeCode => read('employee_code');
  String? get name => read('name');
  String? get email => read('email');
  String? get designation => read('designation');
  String? get department => read('department');
  DateTime? get joiningDate => read('joining_date');
  bool get isActive => read('is_active') ?? false;
  int get yearsOfService => read('years_of_service') ?? 0;

  /// Decided by the backend (active and more than 5 years). Never recomputed in the app;
  /// a missing value means "not highlighted", never a false green.
  bool get isHighlighted => read('is_highlighted') ?? false;
}
