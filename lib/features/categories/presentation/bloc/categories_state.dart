import 'package:equatable/equatable.dart';
import '../../../home/domain/entities/article_entity.dart';

enum CategoriesStatus { initial, loading, success, failure }

class CategoriesState extends Equatable {
  final CategoriesStatus status;
  final List<ArticleEntity> articles;
  final String? selectedCategory;
  final String? errorMessage;

  const CategoriesState({
    this.status = CategoriesStatus.initial,
    this.articles = const [],
    this.selectedCategory,
    this.errorMessage,
  });

  CategoriesState copyWith({
    CategoriesStatus? status,
    List<ArticleEntity>? articles,
    String? selectedCategory,
    String? errorMessage,
  }) =>
      CategoriesState(
        status: status ?? this.status,
        articles: articles ?? this.articles,
        selectedCategory: selectedCategory ?? this.selectedCategory,
        errorMessage: errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props =>
      [status, articles, selectedCategory, errorMessage];
}