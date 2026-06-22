import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/article_model.dart';

abstract class HomeLocalDataSource {
  Future<void> cacheArticles(List<ArticleModel> articles);
  List<ArticleModel> getCachedArticles();
  bool isCacheValid();
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  final LocalStorage _localStorage;
  static const String _cacheTimeKey = 'ARTICLES_CACHE_TIME';

  const HomeLocalDataSourceImpl({required LocalStorage localStorage})
      : _localStorage = localStorage;

  @override
  Future<void> cacheArticles(List<ArticleModel> articles) async {
    try {
      await _localStorage.setString(
        AppConstants.cachedArticlesKey,
        ArticleModel.encodeList(articles),
      );
      // Save cache timestamp
      await _localStorage.setString(
        _cacheTimeKey,
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache articles: $e');
    }
  }

  @override
  List<ArticleModel> getCachedArticles() {
    try {
      final jsonString =
          _localStorage.getString(AppConstants.cachedArticlesKey);
      if (jsonString == null) return [];
      return ArticleModel.decodeList(jsonString);
    } catch (_) {
      return [];
    }
  }

  @override
  bool isCacheValid() {
    final timeString = _localStorage.getString(_cacheTimeKey);
    if (timeString == null) return false;
    final cacheTime = DateTime.tryParse(timeString);
    if (cacheTime == null) return false;
    return DateTime.now().difference(cacheTime) < AppConstants.cacheValidDuration;
  }
}