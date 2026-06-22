import '../../../../core/errors/failures.dart';
import '../../../home/domain/entities/article_entity.dart';
import '../repositories/favorites_repository.dart';

class GetFavoritesUseCase {
  final FavoritesRepository _repository;
  const GetFavoritesUseCase(this._repository);

  Future<({List<ArticleEntity> articles, Failure? failure})> call() =>
      _repository.getFavorites();
}