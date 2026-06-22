import 'package:dio/dio.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/dio_client.dart';
import '../../../home/data/models/article_model.dart';

abstract class SearchRemoteDataSource {
  Future<List<ArticleModel>> searchArticles({
    required String query,
    int page = 1,
  });
}

class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  final DioClient _dioClient;
  const SearchRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<List<ArticleModel>> searchArticles({
    required String query,
    int page = 1,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        '/everything',
        queryParameters: {
          'q': query,
          'pageSize': 20,
          'page': page,
          'sortBy': 'relevancy',
          'language': 'en',
        },
      );

      if (response.statusCode == 200) {
        final articles = response.data['articles'] as List<dynamic>? ?? [];
        return ArticleModel.fromJsonList(articles);
      }

      throw ServerException(
        message: response.data['message'] ?? 'Search failed',
        statusCode: response.statusCode,
      );
    } on DioException catch (e) {
      throw ServerException(
        message: e.error?.toString() ?? 'Search request failed',
        statusCode: e.response?.statusCode,
      );
    }
  }
}