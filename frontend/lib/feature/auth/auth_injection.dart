import 'package:employee_management/core/config/dio.dart';
import 'package:employee_management/feature/auth/data/data_source_impl/auth_local_data_source_impl.dart';
import 'package:employee_management/feature/auth/data/data_source_impl/auth_remote_data_source_impl.dart';
import 'package:employee_management/feature/auth/data/repo_impl/auth_repo_impl.dart';
import 'package:employee_management/feature/auth/data/session/auth_interceptor.dart';
import 'package:employee_management/feature/auth/data/session/auth_session.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_local_data_source.dart';
import 'package:employee_management/feature/auth/domain/data_source/auth_remote_data_source.dart';
import 'package:employee_management/feature/auth/domain/repo/auth_repo.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth/auth_cubit.dart';
import 'package:employee_management/feature/auth/presentation/cubit/login/login_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the auth feature and plugs its interceptor into the one `api`
/// client, so every request carries the token.
void initAuthInjection(GetIt sl) {
  //* Cubits: AuthCubit is created once by App; LoginCubit by the login page.
  sl.registerFactory(() => AuthCubit(repo: sl()));
  sl.registerFactory(() => LoginCubit(repo: sl()));

  //* Repository
  sl.registerLazySingleton<AuthRepo>(
    () => AuthRepoImpl(remote: sl(), local: sl(), session: sl()),
  );

  //* Data sources and the session
  sl.registerLazySingleton<AuthRemoteDataSource>(AuthRemoteDataSourceImpl.new);
  sl.registerLazySingleton<AuthLocalDataSource>(AuthLocalDataSourceImpl.new);
  final session = AuthSession();
  sl.registerSingleton(session);
  api.interceptors.add(AuthInterceptor(session));
}
