import '../../../../core/errors/failures.dart';
import '../repositories/favorites_repository.dart';

class RemoveFavoriteUseCase {
  final FavoritesRepository _repository;
  const RemoveFavoriteUseCase(this._repository);

  Future<({bool success, Failure? failure})> call(String articleId) =>
      _repository.removeFavorite(articleId);
}