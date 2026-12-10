import 'package:employee_management/app.dart';
import 'package:employee_management/injection_container.dart';
import 'package:material_ui/material_ui.dart';

/// Registers dependencies (reading the saved theme), then shows the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();

  runApp(const App());
}
