import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// The places the home shell can show.
enum HomeDestination {
  dashboard('Dashboard', LucideIcons.layoutDashboard),
  employees('Employees', LucideIcons.users);

  const HomeDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}
