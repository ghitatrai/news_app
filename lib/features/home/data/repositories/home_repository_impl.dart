import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/home_repository.dart';
import '../datasources/home_local_datasource.dart';
import '../datasources/home_remote_datasource.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remote;
  final HomeLocalDataSource _local;
  final NetworkInfo _networkInfo;

  const HomeRepositoryImpl({
    required HomeRemoteDataSource remote,
    required HomeLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

@override
Future<({List<ArticleEntity> articles, Failure? failure})>
    getBreakingNews({int page = 1}) async {
  if (await _networkInfo.isConnected) {
    try {
      final articles = await _remote.getBreakingNews(page: page);
      if (page == 1) await _local.cacheArticles(articles);
      return (articles: List<ArticleEntity>.from(articles), failure: null);
    } on ServerException catch (e) {
      return _tryCache(ServerFailure(e.message));
    }
  }
  return _tryCache(
    const NetworkFailure('No internet. Showing cached news.'),
  );
}

 @override
Future<({List<ArticleEntity> articles, Failure? failure})>
    getTopHeadlines({String? category, int page = 1}) async {
  if (await _networkInfo.isConnected) {
    try {
      final articles = await _remote.getTopHeadlines(
        category: category,
        page: page,
      );
      return (articles: List<ArticleEntity>.from(articles), failure: null);
    } on ServerException catch (e) {
      return (articles: <ArticleEntity>[], failure: ServerFailure(e.message));
    }
  }
  return _tryCache(
    const NetworkFailure('No internet. Showing cached headlines.'),
  );
}

  @override
  Future<({List<ArticleEntity> articles, Failure? failure})>
      getCachedArticles() async {
    return _tryCache(null);
  }

  /// Try to return cached data. If cache is empty, return the [fallback] failure.
// REPLACE the entire _tryCache method:
({List<ArticleEntity> articles, Failure? failure}) _tryCache(
  Failure? fallback,
) {
  final cached = _local.getCachedArticles();
  if (cached.isNotEmpty) {
    return (articles: List<ArticleEntity>.from(cached), failure: fallback);
  }
  return (
    articles: <ArticleEntity>[],
    failure: fallback ?? const CacheFailure('No cached articles available'),
  );
}
}