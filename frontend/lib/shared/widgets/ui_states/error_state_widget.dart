import 'package:employee_management/shared/utils/exception/error_handler.dart';
import 'package:employee_management/shared/widgets/ui_states/empty_state_widget.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// What failed, why (icon and message matching the cause) and a Retry button,
/// so a failed load is never a dead end.
class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    super.key,
    required this.title,
    required this.error,
    required this.onRetry,
  });

  final String title;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyStateWidget(
      icon: _icon(ErrorHandler.kindOf(error)),
      title: title,
      subtitle: ErrorHandler.getErrorMessage(error),
      isError: true,
      action: FilledButton.icon(
        onPressed: onRetry,
        icon: const Icon(LucideIcons.refreshCw, size: 18),
        label: const Text('Retry'),
      ),
    );
  }

  static IconData _icon(ErrorKind kind) => switch (kind) {
    ErrorKind.offline => LucideIcons.wifiOff,
    ErrorKind.timeout => LucideIcons.timer,
    ErrorKind.unauthorized => LucideIcons.lockKeyhole,
    ErrorKind.tooManyRequests => LucideIcons.hourglass,
    ErrorKind.server => LucideIcons.serverCrash,
    ErrorKind.badData => LucideIcons.fileWarning,
    ErrorKind.unknown => LucideIcons.triangleAlert,
  };
}
