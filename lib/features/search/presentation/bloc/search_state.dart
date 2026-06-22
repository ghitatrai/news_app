import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/article_entity.dart';

enum SearchStatus { idle, loading, success, failure, empty }

class SearchState extends Equatable {
  final SearchStatus status;
  final List<ArticleEntity> results;
  final List<String> recentSearches;
  final String query;
  final String? errorMessage;

  const SearchState({
    this.status = SearchStatus.idle,
    this.results = const [],
    this.recentSearches = const [],
    this.query = '',
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    List<ArticleEntity>? results,
    List<String>? recentSearches,
    String? query,
    String? errorMessage,
  }) =>
      SearchState(
        status: status ?? this.status,
        results: results ?? this.results,
        recentSearches: recentSearches ?? this.recentSearches,
        query: query ?? this.query,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, results, recentSearches, query, errorMessage];
}