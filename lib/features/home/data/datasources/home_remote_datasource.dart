import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../models/article_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<ArticleModel>> getBreakingNews({int page = 1});
  Future<List<ArticleModel>> getTopHeadlines({
    String? category,
    int page = 1,
  });
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final DioClient _dioClient;

  const HomeRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<ArticleModel>> getBreakingNews({int page = 1}) async {
    try {
      final response = await _dioClient.dio.get(
        '/top-headlines',
        queryParameters: {
          'country': 'us',
          'pageSize': 10,    // Fewer for carousel
          'page': page,
        },
      );
      return _parseArticles(response);
    } on DioException catch (e) {
      throw ServerException(
        message: e.error?.toString() ?? 'Failed to fetch breaking news',
        statusCode: e.response?.statusCode,
      );
    }
  }

  @override
  Future<List<ArticleModel>> getTopHeadlines({
    String? category,
    int page = 1,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        '/top-headlines',
        queryParameters: {
          'country': 'us',
          'pageSize': 20,
          'page': page,
          if (category != null) 'category': category,
        },
      );
      return _parseArticles(response);
    } on DioException catch (e) {
      throw ServerException(
        message: e.error?.toString() ?? 'Failed to fetch headlines',
        statusCode: e.response?.statusCode,
      );
    }
  }

  List<ArticleModel> _parseArticles(Response response) {
    if (response.statusCode == 200) {
      final articles = response.data['articles'] as List<dynamic>? ?? [];
      return ArticleModel.fromJsonList(articles);
    }
    throw ServerException(
      message: response.data['message'] ?? 'Unexpected response',
      statusCode: response.statusCode,
    );
  }
}