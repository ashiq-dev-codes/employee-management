import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:get_it/get_it.dart';

void initThemeInjection(GetIt sl) {
  //* Cubit: created once by App, above every page.
  sl.registerFactory(ThemeCubit.new);
}
