import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../home/data/models/article_model.dart';
import '../../../home/domain/entities/article_entity.dart';

abstract class FavoritesLocalDataSource {
  Future<void> saveFavorite(ArticleEntity article);
  Future<void> removeFavorite(String articleId);
  List<ArticleModel> getFavorites();
  bool isFavorite(String articleId);
}

class FavoritesLocalDataSourceImpl implements FavoritesLocalDataSource {
  final LocalStorage _localStorage;

  const FavoritesLocalDataSourceImpl({required LocalStorage localStorage})
      : _localStorage = localStorage;

  @override
  Future<void> saveFavorite(ArticleEntity article) async {
    try {
      final favorites = getFavorites();
      // Avoid duplicates
      if (favorites.any((a) => a.id == article.id)) return;

      final model = _toModel(article);
      favorites.add(model);
      await _localStorage.setString(
        AppConstants.favoritesKey,
        ArticleModel.encodeList(favorites),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to save favorite: $e');
    }
  }

  @override
  Future<void> removeFavorite(String articleId) async {
    try {
      final favorites = getFavorites()
        ..removeWhere((a) => a.id == articleId);
      await _localStorage.setString(
        AppConstants.favoritesKey,
        ArticleModel.encodeList(favorites),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to remove favorite: $e');
    }
  }

  @override
  List<ArticleModel> getFavorites() {
    try {
      final jsonString = _localStorage.getString(AppConstants.favoritesKey);
      if (jsonString == null || jsonString.isEmpty) return [];
      return ArticleModel.decodeList(jsonString);
    } catch (_) {
      return [];
    }
  }

  @override
  bool isFavorite(String articleId) =>
      getFavorites().any((a) => a.id == articleId);

  ArticleModel _toModel(ArticleEntity entity) => ArticleModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        content: entity.content,
        imageUrl: entity.imageUrl,
        author: entity.author,
        sourceName: entity.sourceName,
        url: entity.url,
        publishedAt: entity.publishedAt,
        category: entity.category,
      );
}