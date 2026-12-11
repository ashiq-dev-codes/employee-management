import 'package:employee_management/feature/auth/auth_injection.dart';
import 'package:employee_management/feature/employee/employee_injection.dart';
import 'package:employee_management/feature/theme/theme_injection.dart';
import 'package:get_it/get_it.dart';

/// The app-wide service locator.
final sl = GetIt.instance;

/// Registers every feature's dependencies.
void initDependencies() {
  initThemeInjection(sl);
  initAuthInjection(sl);
  initEmployeeInjection(sl);
}
