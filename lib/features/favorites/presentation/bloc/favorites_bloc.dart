import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_favorites_usecase.dart';
import '../../domain/usecases/remove_favorite_usecase.dart';
import '../../domain/usecases/save_favorite_usecase.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final GetFavoritesUseCase _getFavorites;
  final SaveFavoriteUseCase _saveFavorite;
  final RemoveFavoriteUseCase _removeFavorite;

  FavoritesBloc({
    required GetFavoritesUseCase getFavorites,
    required SaveFavoriteUseCase saveFavorite,
    required RemoveFavoriteUseCase removeFavorite,
  })  : _getFavorites = getFavorites,
        _saveFavorite = saveFavorite,
        _removeFavorite = removeFavorite,
        super(const FavoritesState()) {
    on<FavoritesLoaded>(_onLoaded);
    on<FavoriteToggled>(_onToggled);
    on<FavoriteRemoved>(_onRemoved);
  }

  Future<void> _onLoaded(
    FavoritesLoaded event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(state.copyWith(status: FavoritesStatus.loading));
    final result = await _getFavorites();
    if (result.failure != null) {
      emit(state.copyWith(
        status: FavoritesStatus.failure,
        errorMessage: result.failure!.message,
      ));
    } else {
      emit(state.copyWith(
        status: FavoritesStatus.success,
        favorites: result.articles,
      ));
    }
  }

  Future<void> _onToggled(
    FavoriteToggled event,
    Emitter<FavoritesState> emit,
  ) async {
    final isCurrentlyFavorite = state.isFavorite(event.article.id);

    // Optimistic UI update — update state immediately
    final updated = isCurrentlyFavorite
        ? state.favorites.where((a) => a.id != event.article.id).toList()
        : [...state.favorites, event.article];

    emit(state.copyWith(favorites: updated));

    // Then persist
    if (isCurrentlyFavorite) {
      await _removeFavorite(event.article.id);
    } else {
      await _saveFavorite(event.article);
    }
  }

  Future<void> _onRemoved(
    FavoriteRemoved event,
    Emitter<FavoritesState> emit,
  ) async {
    final updated =
        state.favorites.where((a) => a.id != event.articleId).toList();
    emit(state.copyWith(favorites: updated));
    await _removeFavorite(event.articleId);
  }
}