import 'package:equatable/equatable.dart';

class ArticleEntity extends Equatable {
  final String id;           // generated from url
  final String title;
  final String? description;
  final String? content;
  final String? imageUrl;
  final String? author;
  final String sourceName;
  final String url;
  final DateTime publishedAt;
  final String? category;

  const ArticleEntity({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.imageUrl,
    this.author,
    required this.sourceName,
    required this.url,
    required this.publishedAt,
    this.category,
  });

  @override
  List<Object?> get props => [id, url];
}