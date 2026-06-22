import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/article_entity.dart';

enum HomeStatus { initial, loading, success, failure, refreshing }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<ArticleEntity> breakingNews;
  final List<ArticleEntity> topHeadlines;
  final String? errorMessage;
  final bool isOffline;
  final bool hasReachedMax;
  final int currentPage;

  const HomeState({
    this.status = HomeStatus.initial,
    this.breakingNews = const [],
    this.topHeadlines = const [],
    this.errorMessage,
    this.isOffline = false,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<ArticleEntity>? breakingNews,
    List<ArticleEntity>? topHeadlines,
    String? errorMessage,
    bool? isOffline,
    bool? hasReachedMax,
    int? currentPage,
  }) =>
      HomeState(
        status: status ?? this.status,
        breakingNews: breakingNews ?? this.breakingNews,
        topHeadlines: topHeadlines ?? this.topHeadlines,
        errorMessage: errorMessage ?? this.errorMessage,
        isOffline: isOffline ?? this.isOffline,
        hasReachedMax: hasReachedMax ?? this.hasReachedMax,
        currentPage: currentPage ?? this.currentPage,
      );

  @override
  List<Object?> get props => [
        status,
        breakingNews,
        topHeadlines,
        errorMessage,
        isOffline,
        hasReachedMax,
        currentPage,
      ];
}