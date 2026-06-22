import '../../../core/di/injection_container.dart';
import '../../../core/storage/local_storage.dart';
import '../data/datasources/favorites_local_datasource.dart';
import '../data/repositories/favorites_repository_impl.dart';
import '../domain/repositories/favorites_repository.dart';
import '../domain/usecases/get_favorites_usecase.dart';
import '../domain/usecases/remove_favorite_usecase.dart';
import '../domain/usecases/save_favorite_usecase.dart';
import '../presentation/bloc/favorites_bloc.dart';

void initFavorites() {
  sl
    ..registerLazySingleton<FavoritesLocalDataSource>(
      () => FavoritesLocalDataSourceImpl(localStorage: sl<LocalStorage>()),
    )
    ..registerLazySingleton<FavoritesRepository>(
      () => FavoritesRepositoryImpl(local: sl<FavoritesLocalDataSource>()),
    )
    ..registerLazySingleton(() => GetFavoritesUseCase(sl<FavoritesRepository>()))
    ..registerLazySingleton(() => SaveFavoriteUseCase(sl<FavoritesRepository>()))
    ..registerLazySingleton(
      () => RemoveFavoriteUseCase(sl<FavoritesRepository>()),
    )
    // Singleton — favorites state must be shared across the whole app
    ..registerLazySingleton(
      () => FavoritesBloc(
        getFavorites: sl<GetFavoritesUseCase>(),
        saveFavorite: sl<SaveFavoriteUseCase>(),
        removeFavorite: sl<RemoveFavoriteUseCase>(),
      ),
    );
}