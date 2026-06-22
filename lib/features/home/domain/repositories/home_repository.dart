import '../../../../core/errors/failures.dart';
import '../entities/article_entity.dart';

abstract class HomeRepository {
  Future<({List<ArticleEntity> articles, Failure? failure})>
      getBreakingNews({int page = 1});

  Future<({List<ArticleEntity> articles, Failure? failure})>
      getTopHeadlines({String? category, int page = 1});

  Future<({List<ArticleEntity> articles, Failure? failure})>
      getCachedArticles();
}