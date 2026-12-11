import 'package:employee_management/app.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the device storage (theme, saved token), registers dependencies,
/// then shows the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStorage.init();
  AppConfig.token = await AppStorage.getToken;
  initDependencies();

  runApp(const App());
}
