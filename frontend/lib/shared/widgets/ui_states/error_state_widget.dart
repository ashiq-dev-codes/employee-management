import 'package:employee_management/shared/widgets/ui_states/empty_state_widget.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What went wrong and a Retry button, so a failed load is never a dead end.
class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTryAgainPressed,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTryAgainPressed;

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: LucideIcons.wifiOff,
      title: title,
      subtitle: subtitle,
      isError: true,
      action: FilledButton.icon(
        onPressed: onTryAgainPressed,
        icon: const Icon(LucideIcons.refreshCw, size: 18),
        label: const Text('Retry'),
      ),
    );
  }
}
