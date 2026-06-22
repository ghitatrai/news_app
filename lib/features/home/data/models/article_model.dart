import 'dart:convert';
import '../../domain/entities/article_entity.dart';

class ArticleModel extends ArticleEntity {
  const ArticleModel({
    required super.id,
    required super.title,
    super.description,
    super.content,
    super.imageUrl,
    super.author,
    required super.sourceName,
    required super.url,
    required super.publishedAt,
    super.category,
  });

  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String? ?? '';
    return ArticleModel(
      // Use url as stable ID (no ID in NewsAPI response)
      id: url.isNotEmpty ? url.hashCode.toString() : DateTime.now().toString(),
      title: json['title'] as String? ?? 'No Title',
      description: json['description'] as String?,
      content: _cleanContent(json['content'] as String?),
      imageUrl: json['urlToImage'] as String?,
      author: _cleanAuthor(json['author'] as String?),
      sourceName: (json['source'] as Map<String, dynamic>?)?['name']
              as String? ??
          'Unknown Source',
      url: url,
      publishedAt: DateTime.tryParse(
            json['publishedAt'] as String? ?? '',
          ) ??
          DateTime.now(),
      category: json['category'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'content': content,
        'urlToImage': imageUrl,
        'author': author,
        'source': {'name': sourceName},
        'url': url,
        'publishedAt': publishedAt.toIso8601String(),
        'category': category,
      };

  static String? _cleanContent(String? content) {
    if (content == null) return null;
    // NewsAPI truncates content with "[+XXXX chars]" — clean it
    final index = content.indexOf('[+');
    return index != -1 ? content.substring(0, index).trim() : content;
  }

  static String? _cleanAuthor(String? author) {
    if (author == null || author.isEmpty) return null;
    // Sometimes author contains a URL — skip it
    if (author.contains('http')) return null;
    return author;
  }

  static List<ArticleModel> fromJsonList(List<dynamic> jsonList) =>
      jsonList
          .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
          .where((a) => a.title != '[Removed]')  // NewsAPI returns removed articles
          .toList();

  static String encodeList(List<ArticleModel> articles) =>
      jsonEncode(articles.map((a) => a.toJson()).toList());

  static List<ArticleModel> decodeList(String jsonString) {
    final list = jsonDecode(jsonString) as List<dynamic>;
    return list
        .map((e) => ArticleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}