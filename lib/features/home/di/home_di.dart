import '../../../core/di/injection_container.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/local_storage.dart';
import '../data/datasources/home_local_datasource.dart';
import '../data/datasources/home_remote_datasource.dart';
import '../data/repositories/home_repository_impl.dart';
import '../domain/repositories/home_repository.dart';
import '../domain/usecases/get_breaking_news_usecase.dart';
import '../domain/usecases/get_top_headlines_usecase.dart';
import '../presentation/bloc/home_bloc.dart';

void initHome() {
  sl
    ..registerLazySingleton<HomeRemoteDataSource>(
      () => HomeRemoteDataSourceImpl(dioClient: sl<DioClient>()),
    )
    ..registerLazySingleton<HomeLocalDataSource>(
      () => HomeLocalDataSourceImpl(localStorage: sl<LocalStorage>()),
    )
    ..registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(
        remote: sl<HomeRemoteDataSource>(),
        local: sl<HomeLocalDataSource>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(
      () => GetBreakingNewsUseCase(sl<HomeRepository>()),
    )
    ..registerLazySingleton(
      () => GetTopHeadlinesUseCase(sl<HomeRepository>()),
    )
    ..registerFactory(
      () => HomeBloc(
        getBreakingNews: sl<GetBreakingNewsUseCase>(),
        getTopHeadlines: sl<GetTopHeadlinesUseCase>(),
      ),
    );
}