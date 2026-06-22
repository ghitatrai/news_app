import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../home/domain/entities/article_entity.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../datasources/favorites_local_datasource.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  final FavoritesLocalDataSource _local;

  const FavoritesRepositoryImpl({required FavoritesLocalDataSource local})
      : _local = local;

  @override
  Future<({bool success, Failure? failure})> saveFavorite(
    ArticleEntity article,
  ) async {
    try {
      await _local.saveFavorite(article);
      return (success: true, failure: null);
    } on CacheException catch (e) {
      return (success: false, failure: CacheFailure(e.message));
    }
  }

  @override
  Future<({bool success, Failure? failure})> removeFavorite(
    String articleId,
  ) async {
    try {
      await _local.removeFavorite(articleId);
      return (success: true, failure: null);
    } on CacheException catch (e) {
      return (success: false, failure: CacheFailure(e.message));
    }
  }

  @override
  Future<({List<ArticleEntity> articles, Failure? failure})>
      getFavorites() async {
    try {
      final favorites = _local.getFavorites();
      return (
        articles: List<ArticleEntity>.from(favorites),
        failure: null,
      );
    } on CacheException catch (e) {
      return (articles: <ArticleEntity>[], failure: CacheFailure(e.message));
    }
  }

  @override
  bool isFavorite(String articleId) => _local.isFavorite(articleId);
}