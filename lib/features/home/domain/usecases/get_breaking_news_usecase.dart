import '../../../../core/errors/failures.dart';
import '../entities/article_entity.dart';
import '../repositories/home_repository.dart';

class GetBreakingNewsUseCase {
  final HomeRepository _repository;
  const GetBreakingNewsUseCase(this._repository);

  Future<({List<ArticleEntity> articles, Failure? failure})> call({
    int page = 1,
  }) =>
      _repository.getBreakingNews(page: page);
}