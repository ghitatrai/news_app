import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../home/domain/entities/article_entity.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasources/search_remote_datasource.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource _remote;
  final NetworkInfo _networkInfo;
  final LocalStorage _localStorage;

  const SearchRepositoryImpl({
    required SearchRemoteDataSource remote,
    required NetworkInfo networkInfo,
    required LocalStorage localStorage,
  })  : _remote = remote,
        _networkInfo = networkInfo,
        _localStorage = localStorage;

  @override
  Future<({List<ArticleEntity> articles, Failure? failure})> searchArticles({
    required String query,
    int page = 1,
  }) async {
    if (!await _networkInfo.isConnected) {
      return (
        articles: <ArticleEntity>[],
        failure: const NetworkFailure(
          'No internet connection. Search requires internet.',
        ),
      );
    }

    try {
      final articles = await _remote.searchArticles(
        query: query,
        page: page,
      );
      await saveRecentSearch(query);
      return (articles: List<ArticleEntity>.from(articles), failure: null);
    } on ServerException catch (e) {
      return (articles: <ArticleEntity>[], failure: ServerFailure(e.message));
    }
  }

  @override
  List<String> getRecentSearches() =>
      _localStorage.getStringList(AppConstants.recentSearchesKey);

  @override
  Future<void> saveRecentSearch(String query) async {
    final searches = getRecentSearches();
    searches
      ..remove(query)   // Remove duplicate
      ..insert(0, query); // Add to front
    final trimmed = searches.take(10).toList(); // Keep max 10
    await _localStorage.setStringList(
      AppConstants.recentSearchesKey,
      trimmed,
    );
  }

  @override
  Future<void> clearRecentSearches() =>
      _localStorage.remove(AppConstants.recentSearchesKey);
}