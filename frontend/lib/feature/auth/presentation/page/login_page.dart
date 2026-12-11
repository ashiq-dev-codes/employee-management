import 'package:employee_management/feature/auth/presentation/widget/login_page/login_brand_panel.dart';
import 'package:employee_management/feature/auth/presentation/widget/login_page/login_form.dart';
import 'package:employee_management/feature/theme/presentation/widget/theme_menu.dart';
import 'package:employee_management/shared/constant/constants.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:employee_management/shared/widgets/brand/brand_mark.dart';
import 'package:material_ui/material_ui.dart';

/// Sign in. Wide screens get a brand panel beside the form; phones get the
/// brand above it.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static const double _splitWidth = 840;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final split = constraints.maxWidth >= _splitWidth;
          final form = _FormColumn(showBrand: !split);

          return Stack(
            children: [
              if (split)
                Row(
                  children: [
                    const Expanded(flex: 5, child: LoginBrandPanel()),
                    Expanded(flex: 4, child: form),
                  ],
                )
              else
                form,
              const SafeArea(
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: ThemeMenu(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FormColumn extends StatelessWidget {
  const _FormColumn({required this.showBrand});

  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showBrand) ...[
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: BrandMark(size: 48),
                  ),
                  kHeight16,
                  Text(
                    'Employee Management',
                    style: AppText.semiBold.textStyle(
                      size: AppFontSize.s14,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  kHeight8,
                ],
                const LoginForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
