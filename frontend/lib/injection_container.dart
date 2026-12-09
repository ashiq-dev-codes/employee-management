import 'package:employee_management/feature/employee/employee_injection.dart';
import 'package:get_it/get_it.dart';

/// The app-wide service locator.
final sl = GetIt.instance;

/// Registers every feature's dependencies.
void initDependencies() {
  initEmployeeInjection(sl);
}
