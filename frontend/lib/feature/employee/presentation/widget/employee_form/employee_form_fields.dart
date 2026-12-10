import 'package:corextra/corextra.dart';
import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/utils/validation/validators.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The six fields of the employee form. Reports every change as a whole
/// [EmployeeInput]; [serverErrors] (the API's `422`, by field name) show under
/// the matching field.
class EmployeeFormFields extends StatefulWidget {
  const EmployeeFormFields({
    super.key,
    required this.initial,
    required this.onChanged,
    this.departments = const [],
    this.serverErrors = const {},
    this.enabled = true,
  });

  final EmployeeInput initial;
  final ValueChanged<EmployeeInput> onChanged;
  final List<String> departments;
  final Map<String, String> serverErrors;
  final bool enabled;

  /// The earliest joining date the API accepts (spec §4).
  static final firstJoiningDate = DateTime(1950);

  @override
  State<EmployeeFormFields> createState() => _EmployeeFormFieldsState();
}

class _EmployeeFormFieldsState extends State<EmployeeFormFields> {
  late final _name = TextEditingController(text: widget.initial.name);
  late final _email = TextEditingController(text: widget.initial.email);
  late final _designation = TextEditingController(
    text: widget.initial.designation,
  );
  late final _date = TextEditingController(
    text: _format(widget.initial.joiningDate),
  );
  late String _department = widget.initial.department;
  late DateTime? _joiningDate = widget.initial.joiningDate;
  late bool _isActive = widget.initial.isActive;

  DateTime get _lastJoiningDate {
    final today = DateUtils.dateOnly(DateTime.now());
    return DateTime(today.year + 1, today.month, today.day);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _designation.dispose();
    _date.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.serverErrors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kGap,
      children: [
        TextFormField(
          controller: _name,
          enabled: widget.enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onChanged: (_) => _report(),
          validator: Validators.name,
          decoration: InputDecoration(
            labelText: 'Full name',
            prefixIcon: const Icon(LucideIcons.userRound, size: 20),
            errorText: errors['name'],
          ),
        ),
        TextFormField(
          controller: _email,
          enabled: widget.enabled,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _report(),
          validator: Validators.email,
          decoration: InputDecoration(
            labelText: 'Work email',
            prefixIcon: const Icon(LucideIcons.mail, size: 20),
            errorText: errors['email'],
          ),
        ),
        TextFormField(
          controller: _designation,
          enabled: widget.enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          onChanged: (_) => _report(),
          validator: (v) => Validators.text(v, 'Enter a designation.'),
          decoration: InputDecoration(
            labelText: 'Designation',
            hintText: 'e.g. Product Designer',
            prefixIcon: const Icon(LucideIcons.briefcase, size: 20),
            errorText: errors['designation'],
          ),
        ),
        _DepartmentField(
          initial: widget.initial.department,
          departments: widget.departments,
          enabled: widget.enabled,
          errorText: errors['department'],
          onChanged: (value) {
            _department = value;
            _report();
          },
        ),
        TextFormField(
          controller: _date,
          enabled: widget.enabled,
          readOnly: true,
          onTap: _pickDate,
          validator: (_) => _validateDate(),
          decoration: InputDecoration(
            labelText: 'Joining date',
            prefixIcon: const Icon(LucideIcons.calendarDays, size: 20),
            suffixIcon: const Icon(LucideIcons.chevronDown, size: 18),
            errorText: errors['joining_date'],
          ),
        ),
        Card.outlined(
          margin: EdgeInsets.zero,
          child: SwitchListTile(
            value: _isActive,
            onChanged: widget.enabled
                ? (value) {
                    setState(() => _isActive = value);
                    _report();
                  }
                : null,
            title: const Text('Active'),
            subtitle: Text(
              errors['is_active'] ?? 'Inactive employees stay on the list but are never highlighted.',
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _joiningDate ?? DateTime.now(),
      firstDate: EmployeeFormFields.firstJoiningDate,
      lastDate: _lastJoiningDate,
      helpText: 'Joining date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _joiningDate = picked;
      _date.text = _format(picked);
    });
    _report();
  }

  String? _validateDate() {
    final date = _joiningDate;
    if (date == null) return 'Enter a joining date.';
    if (date.isBefore(EmployeeFormFields.firstJoiningDate) ||
        date.isAfter(_lastJoiningDate)) {
      return 'Enter a date between 1 Jan 1950 and one year from today.';
    }
    return null;
  }

  void _report() => widget.onChanged(
    EmployeeInput(
      name: _name.text,
      email: _email.text,
      designation: _designation.text,
      department: _department,
      joiningDate: _joiningDate,
      isActive: _isActive,
    ),
  );

  static String _format(DateTime? date) =>
      date.formatDate(outputFormat: 'd MMM yyyy') ?? '';
}

/// Department as free text, suggesting the departments already in use.
class _DepartmentField extends StatelessWidget {
  const _DepartmentField({
    required this.initial,
    required this.departments,
    required this.enabled,
    required this.errorText,
    required this.onChanged,
  });

  final String initial;
  final List<String> departments;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      initialValue: TextEditingValue(text: initial),
      optionsBuilder: (value) {
        final query = value.text.trim().toLowerCase();
        return departments.where(
          (d) => d.toLowerCase().contains(query) && d.toLowerCase() != query,
        );
      },
      onSelected: onChanged,
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: onChanged,
            onFieldSubmitted: (_) => onSubmitted(),
            validator: (v) => Validators.text(v, 'Enter a department.'),
            decoration: InputDecoration(
              labelText: 'Department',
              hintText: 'e.g. Engineering',
              prefixIcon: const Icon(LucideIcons.building2, size: 20),
              errorText: errorText,
            ),
          ),
    );
  }
}
