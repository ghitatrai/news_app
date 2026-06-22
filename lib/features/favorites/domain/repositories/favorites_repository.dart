import '../../../../core/errors/failures.dart';
import '../../../home/domain/entities/article_entity.dart';

abstract class FavoritesRepository {
  Future<({bool success, Failure? failure})> saveFavorite(
    ArticleEntity article,
  );

  Future<({bool success, Failure? failure})> removeFavorite(String articleId);

  Future<({List<ArticleEntity> articles, Failure? failure})> getFavorites();

  bool isFavorite(String articleId);
}