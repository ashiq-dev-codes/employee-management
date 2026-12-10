import 'package:corextra/corextra.dart';
import 'package:employee_management/shared/text_styles/app_text.dart';
import 'package:employee_management/shared/text_styles/sizes/app_font_size.dart';
import 'package:material_ui/material_ui.dart';

/// "Good morning, Admin" and today's date.
class DashboardGreeting extends StatelessWidget {
  const DashboardGreeting({super.key, this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final part = switch (now.hour) {
      < 12 => 'morning',
      < 17 => 'afternoon',
      _ => 'evening',
    };
    final who = name == null ? '' : ', $name';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good $part$who',
          style: AppText.bold.textStyle(size: AppFontSize.s24),
        ),
        Text(
          now.formatDate(outputFormat: 'EEEE, d MMMM yyyy') ?? '',
          style: AppText.regular.textStyle(
            size: AppFontSize.s14,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
