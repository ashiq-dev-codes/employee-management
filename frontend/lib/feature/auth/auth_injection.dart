import 'package:employee_management/feature/auth/data/data_source_impl/auth_data_source_impl.dart';
import 'package:employee_management/feature/auth/data/repo_impl/auth_repo_impl.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_data_source.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:get_it/get_it.dart';

void initAuthInjection(GetIt sl) {
  //* Cubit: one for the whole app, so `DioExtras` can end the session.
  sl.registerLazySingleton(
    () => AuthCubit(repo: sl()),
    dispose: (cubit) => cubit.close(),
  );

  //* Repository
  sl.registerLazySingleton<AuthRepo>(() => AuthRepoImpl(remote: sl()));

  //* Data sources
  sl.registerLazySingleton<AuthDataSource>(AuthDataSourceImpl.new);
}
