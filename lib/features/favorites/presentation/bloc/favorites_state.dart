import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/article_entity.dart';

enum FavoritesStatus { initial, loading, success, failure }

class FavoritesState extends Equatable {
  final FavoritesStatus status;
  final List<ArticleEntity> favorites;
  final String? errorMessage;

  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.favorites = const [],
    this.errorMessage,
  });

  bool isFavorite(String articleId) =>
      favorites.any((a) => a.id == articleId);

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<ArticleEntity>? favorites,
    String? errorMessage,
  }) =>
      FavoritesState(
        status: status ?? this.status,
        favorites: favorites ?? this.favorites,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [status, favorites, errorMessage];
}