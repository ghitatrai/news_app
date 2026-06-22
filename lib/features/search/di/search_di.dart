import '../../../core/di/injection_container.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_info.dart';
import '../../../core/storage/local_storage.dart';
import '../data/datasources/search_remote_datasource.dart';
import '../data/repositories/search_repository_impl.dart';
import '../domain/repositories/search_repository.dart';
import '../domain/usecases/search_articles_usecase.dart';
import '../presentation/bloc/search_bloc.dart';

void initSearch() {
  sl
    ..registerLazySingleton<SearchRemoteDataSource>(
      () => SearchRemoteDataSourceImpl(dioClient: sl<DioClient>()),
    )
    ..registerLazySingleton<SearchRepository>(
      () => SearchRepositoryImpl(
        remote: sl<SearchRemoteDataSource>(),
        networkInfo: sl<NetworkInfo>(),
        localStorage: sl<LocalStorage>(),
      ),
    )
    ..registerLazySingleton(() => SearchArticlesUseCase(sl<SearchRepository>()))
    ..registerFactory(
      () => SearchBloc(
        searchArticles: sl<SearchArticlesUseCase>(),
        repository: sl<SearchRepository>(),
      ),
    );
}