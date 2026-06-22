import '../../../../core/errors/failures.dart';
import '../entities/article_entity.dart';
import '../repositories/home_repository.dart';

class GetTopHeadlinesUseCase {
  final HomeRepository _repository;
  const GetTopHeadlinesUseCase(this._repository);

  Future<({List<ArticleEntity> articles, Failure? failure})> call({
    String? category,
    int page = 1,
  }) =>
      _repository.getTopHeadlines(category: category, page: page);
}