import '../../../../core/errors/failures.dart';
import '../../../home/domain/entities/article_entity.dart';
import '../repositories/search_repository.dart';

class SearchParams {
  final String query;
  final int page;
  const SearchParams({required this.query, this.page = 1});
}

class SearchArticlesUseCase {
  final SearchRepository _repository;
  const SearchArticlesUseCase(this._repository);

  Future<({List<ArticleEntity> articles, Failure? failure})> call(
    SearchParams params,
  ) {
    if (params.query.trim().isEmpty) {
      return Future.value((
        articles: <ArticleEntity>[],
        failure: const ValidationFailure('Search query cannot be empty'),
      ));
    }
    return _repository.searchArticles(
      query: params.query.trim(),
      page: params.page,
    );
  }
}