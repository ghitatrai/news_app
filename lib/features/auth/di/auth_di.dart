import 'package:get_it/get_it.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/local_storage.dart';
import '../data/datasources/auth_local_datasource.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/check_auth_usecase.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/logout_usecase.dart';
import '../domain/usecases/register_usecase.dart';
import '../presentation/bloc/auth_bloc.dart';

void initAuth() {
  sl
    // Data Sources
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(localStorage: sl<LocalStorage>()),
    )

    // Repository
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: sl<AuthRemoteDataSource>(),
        local: sl<AuthLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )

    // Use Cases
    ..registerLazySingleton(() => LoginUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => RegisterUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => LogoutUseCase(sl<AuthRepository>()))
    ..registerLazySingleton(() => CheckAuthUseCase(sl<AuthRepository>()))

    // BLoC
    ..registerLazySingleton(
      () => AuthBloc(
        loginUseCase: sl<LoginUseCase>(),
        registerUseCase: sl<RegisterUseCase>(),
        logoutUseCase: sl<LogoutUseCase>(),
        checkAuthUseCase: sl<CheckAuthUseCase>(),
        localDataSource: sl<AuthLocalDataSource>(),
      ),
    );
}