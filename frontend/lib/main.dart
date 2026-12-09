import 'package:employee_management/app.dart';
import 'package:employee_management/injection_container.dart';
import 'package:material_ui/material_ui.dart';

/// Registers dependencies, then shows the app.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initDependencies();

  runApp(const App());
}
