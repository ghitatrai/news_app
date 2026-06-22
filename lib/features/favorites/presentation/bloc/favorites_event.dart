import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/article_entity.dart';

abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();
  @override
  List<Object?> get props => [];
}

class FavoritesLoaded extends FavoritesEvent {
  const FavoritesLoaded();
}

class FavoriteToggled extends FavoritesEvent {
  final ArticleEntity article;
  const FavoriteToggled({required this.article});

  @override
  List<Object?> get props => [article];
}

class FavoriteRemoved extends FavoritesEvent {
  final String articleId;
  const FavoriteRemoved({required this.articleId});

  @override
  List<Object?> get props => [articleId];
}