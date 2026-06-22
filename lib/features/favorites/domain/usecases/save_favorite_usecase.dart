import '../../../../core/errors/failures.dart';
import '../../../home/domain/entities/article_entity.dart';
import '../repositories/favorites_repository.dart';

class SaveFavoriteUseCase {
  final FavoritesRepository _repository;
  const SaveFavoriteUseCase(this._repository);

  Future<({bool success, Failure? failure})> call(ArticleEntity article) =>
      _repository.saveFavorite(article);
}