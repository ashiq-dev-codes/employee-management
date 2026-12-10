import 'package:employee_management/feature/theme/data/repo_impl/theme_repo_impl.dart';
import 'package:employee_management/feature/theme/domain/repo/theme_repo.dart';
import 'package:employee_management/feature/theme/presentation/cubit/theme_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Registers the theme feature. The saved choice is read here, before the
/// first frame, so the app never flashes the wrong theme on launch.
Future<void> initThemeInjection(GetIt sl) async {
  final prefs = await SharedPreferencesWithCache.create(
    cacheOptions: const SharedPreferencesWithCacheOptions(
      allowList: {ThemeRepoImpl.key},
    ),
  );

  //* Cubit: created once by App, above every page.
  sl.registerFactory(() => ThemeCubit(repo: sl()));

  //* Repository
  sl.registerLazySingleton<ThemeRepo>(() => ThemeRepoImpl(prefs));
}
