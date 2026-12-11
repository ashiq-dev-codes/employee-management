import 'package:employee_management/feature/auth/presentation/cubit/login/login_cubit.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/utils/extension/motion_extension.dart';
import 'package:employee_management/shared/utils/validation/validators.dart';
import 'package:employee_management/shared/widgets/ui_states/message_banner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Email and password, checked here first and then by the server. A `422`
/// shows under its field; any other failure, or [notice], in a banner.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, this.notice});

  final String? notice;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();

    // The seeded demo admin (backend AdminSeeder); release builds drop this.
    if (kDebugMode) {
      _email.text = 'admin@example.com';
      _password.text = 'password';
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LoginCubit>().state;
    final submitting = state is LoginSubmitting || state is LoginSuccess;
    final failure = state is LoginFailure ? state : null;
    final fieldErrors = failure?.fieldErrors ?? const {};
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final banner = switch ((failure, widget.notice)) {
      (final failure?, _) when fieldErrors.isEmpty => MessageBanner.error(
        ErrorHandler.getErrorMessage(failure.error),
        key: const ValueKey('error'),
      ),
      (null, final notice?) when state is LoginIdle => MessageBanner.info(
        notice,
        key: const ValueKey('notice'),
      ),
      _ => const SizedBox.shrink(key: ValueKey('none')),
    };

    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                'Sign in',
                style: AppText.bold.textStyle(size: AppFontSize.s28),
              ),
            ),
            kHeight4,
            Text(
              'Admins only. Use your work email and password.',
              style: AppText.regular.textStyle(
                size: AppFontSize.s14,
                color: muted,
              ),
            ),
            kHeight24,
            AnimatedSize(
              duration: context.motion(kDurationMedium),
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: context.motion(kDurationMedium),
                child: banner,
              ),
            ),
            TextFormField(
              controller: _email,
              enabled: !submitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [
                AutofillHints.email,
                AutofillHints.username,
              ],
              onChanged: (_) => _clearServerError(),
              validator: Validators.email,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: const Icon(LucideIcons.mail, size: 20),
                errorText: fieldErrors['email'],
                errorMaxLines: 3,
              ),
            ),
            kHeight16,
            TextFormField(
              controller: _password,
              enabled: !submitting,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onChanged: (_) => _clearServerError(),
              onFieldSubmitted: (_) => _submit(),
              validator: (value) =>
                  (value ?? '').isEmpty ? 'Enter your password.' : null,
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(LucideIcons.lockKeyhole, size: 20),
                errorText: fieldErrors['password'],
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscure ? LucideIcons.eye : LucideIcons.eyeOff,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            kHeight24,
            FilledButton(
              onPressed: submitting ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: AnimatedSwitcher(
                duration: context.motion(kDurationFast),
                child: submitting
                    ? const SizedBox.square(
                        key: ValueKey('busy'),
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          semanticsLabel: 'Signing in',
                        ),
                      )
                    : const Text('Sign in', key: ValueKey('idle')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _clearServerError() => context.read<LoginCubit>().clearError();

  void _submit() {
    setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    context.read<LoginCubit>().signIn(
      email: _email.text,
      password: _password.text,
    );
  }
}
