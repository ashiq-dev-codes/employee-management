import 'package:employee_management/core/model/employee/employee_input.dart';
import 'package:employee_management/core/model/employee/employee_model.dart';
import 'package:employee_management/feature/employee/presentation/cubit/employee_form/employee_form_cubit.dart';
import 'package:employee_management/feature/employee/presentation/widget/employee_form/employee_form_fields.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/widgets/ui_states/message_banner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the add form ([employee] null) or the edit form: a dialog from
/// 600 px, a full-screen page on phones. Returns the employee the server
/// saved, or null when the admin cancels.
Future<EmployeeModel?> showEmployeeForm(
  BuildContext context, {
  EmployeeModel? employee,
  List<String> departments = const [],
}) {
  final fullScreen = MediaQuery.sizeOf(context).width < 600;
  final form = EmployeeForm(
    employee: employee,
    departments: departments,
    fullScreen: fullScreen,
  );
  if (fullScreen) {
    return Navigator.of(context).push<EmployeeModel>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => form),
    );
  }
  return showDialog<EmployeeModel>(
    context: context,
    barrierDismissible: false,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: form,
      ),
    ),
  );
}

/// The add / edit form with its own [EmployeeFormCubit]. Checks every field
/// against spec §4 before saving and shows the server's `422` under the
/// matching field. Asks before throwing away unsaved changes.
class EmployeeForm extends StatelessWidget {
  const EmployeeForm({
    super.key,
    this.employee,
    this.departments = const [],
    this.fullScreen = false,
  });

  final EmployeeModel? employee;
  final List<String> departments;
  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<EmployeeFormCubit>(),
      child: _EmployeeFormBody(
        employee: employee,
        departments: departments,
        fullScreen: fullScreen,
      ),
    );
  }
}

class _EmployeeFormBody extends StatefulWidget {
  const _EmployeeFormBody({
    required this.employee,
    required this.departments,
    required this.fullScreen,
  });

  final EmployeeModel? employee;
  final List<String> departments;
  final bool fullScreen;

  @override
  State<_EmployeeFormBody> createState() => _EmployeeFormBodyState();
}

class _EmployeeFormBodyState extends State<_EmployeeFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final EmployeeInput _initial = widget.employee == null
      ? EmployeeInput(
          name: '',
          email: '',
          designation: '',
          department: '',
          joiningDate: DateUtils.dateOnly(DateTime.now()),
          isActive: true,
        )
      : EmployeeInput.fromEmployee(widget.employee!);
  late EmployeeInput _value = _initial;
  bool _submitted = false;

  bool get _isEdit => widget.employee != null;
  bool get _dirty => _value != _initial;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<EmployeeFormCubit>().state;
    final saving = state is EmployeeFormSaving || state is EmployeeFormSaved;
    final failure = state is EmployeeFormFailure ? state : null;
    final fieldErrors = failure?.fieldErrors ?? const <String, String>{};
    final title = _isEdit ? 'Edit employee' : 'Add employee';

    final fields = Form(
      key: _formKey,
      autovalidateMode: _submitted
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: EmployeeFormFields(
        initial: _initial,
        departments: widget.departments,
        enabled: !saving,
        serverErrors: fieldErrors,
        onChanged: (value) {
          context.read<EmployeeFormCubit>().clearError();
          setState(() => _value = value);
        },
      ),
    );
    final banner = failure != null && fieldErrors.isEmpty
        ? MessageBanner.error(ErrorHandler.getErrorMessage(failure.error))
        : null;
    final saveButton = _SaveButton(
      saving: saving,
      onPressed: saving ? null : _save,
    );

    return BlocListener<EmployeeFormCubit, EmployeeFormState>(
      listener: (context, state) {
        if (state is EmployeeFormSaved) {
          Navigator.of(context).pop(state.employee);
        }
      },
      child: PopScope<EmployeeModel>(
        canPop: !_dirty || saving,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          if (await _confirmDiscard(context) && context.mounted) {
            Navigator.of(context).pop();
          }
        },
        child: widget.fullScreen
            ? Scaffold(
                appBar: AppBar(
                  leading: IconButton(
                    tooltip: 'Close',
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  title: Text(title),
                  actions: [
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: saveButton,
                    ),
                  ],
                ),
                body: SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (widget.employee?.employeeCode case final code?)
                          _CodeLine(code: code),
                        ?banner,
                        fields,
                      ],
                    ),
                  ),
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DialogHeader(
                    title: title,
                    code: widget.employee?.employeeCode,
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                      child: fields,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ?banner,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          spacing: 12,
                          children: [
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.of(context).maybePop(),
                              child: const Text('Cancel'),
                            ),
                            saveButton,
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _save() {
    setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<EmployeeFormCubit>().save(_value, id: widget.employee?.id);
  }

  static Future<bool> _confirmDiscard(BuildContext context) async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('What you changed in this form will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return discard ?? false;
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, required this.code});

  final String title;
  final String? code;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.bold.textStyle(size: AppFontSize.s20),
                  ),
                ),
                if (code != null) _CodeLine(code: code!),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close',
            icon: const Icon(LucideIcons.x),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }
}

class _CodeLine extends StatelessWidget {
  const _CodeLine({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 8),
      child: Text(
        'Employee ID $code',
        style: AppText.regular.textStyle(
          size: AppFontSize.s13,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({required this.saving, required this.onPressed});

  final bool saving;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      child: AnimatedSwitcher(
        duration: context.motion(kDurationFast),
        child: saving
            ? const SizedBox.square(
                key: ValueKey('busy'),
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: 'Saving',
                ),
              )
            : const Text('Save', key: ValueKey('idle')),
      ),
    );
  }
}
