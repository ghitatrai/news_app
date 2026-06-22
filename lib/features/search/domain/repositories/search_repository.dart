import '../../../../core/errors/failures.dart';
import '../../../home/domain/entities/article_entity.dart';

abstract class SearchRepository {
  Future<({List<ArticleEntity> articles, Failure? failure})> searchArticles({
    required String query,
    int page = 1,
  });

  List<String> getRecentSearches();
  Future<void> saveRecentSearch(String query);
  Future<void> clearRecentSearches();
}