import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../storage/local_storage.dart';

class DioClient {
  late final Dio _dio;
  final LocalStorage _localStorage;

  DioClient({required LocalStorage localStorage})
      : _localStorage = localStorage {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(
          milliseconds: AppConstants.connectTimeout,
        ),
        receiveTimeout: const Duration(
          milliseconds: AppConstants.receiveTimeout,
        ),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _dio.interceptors.addAll([
      _AuthInterceptor(_localStorage),
      _LoggingInterceptor(),
      _ErrorInterceptor(),
    ]);
  }

  Dio get dio => _dio;
}

// ─── Auth Interceptor ────────────────────────────────────────────────────────
// Automatically attaches the API key to every request
class _AuthInterceptor extends Interceptor {
  final LocalStorage _localStorage;

  _AuthInterceptor(this._localStorage);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    // Attach NewsAPI key as query param
    options.queryParameters['apiKey'] = AppConstants.apiKey;

    // If we had a JWT token system, we'd add it here:
    // final token = _localStorage.getString(AppConstants.authTokenKey);
    // if (token != null) {
    //   options.headers['Authorization'] = 'Bearer $token';
    // }

    handler.next(options);
  }
}

// ─── Logging Interceptor ─────────────────────────────────────────────────────
// Prints requests and responses in debug mode
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // ignore: avoid_print
    print('📤 REQUEST: ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // ignore: avoid_print
    print('📥 RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // ignore: avoid_print
    print('❌ ERROR: ${err.message}');
    handler.next(err);
  }
}

// ─── Error Interceptor ───────────────────────────────────────────────────────
// Normalizes Dio errors into our custom exceptions
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        err = DioException(
          requestOptions: err.requestOptions,
          error: 'Connection timed out. Please check your internet.',
          type: err.type,
        );
        break;

      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode;
        final message = _extractErrorMessage(err.response);
        err = DioException(
          requestOptions: err.requestOptions,
          response: err.response,
          error: 'Server error ($statusCode): $message',
          type: err.type,
        );
        break;

      case DioExceptionType.connectionError:
        err = DioException(
          requestOptions: err.requestOptions,
          error: 'No internet connection.',
          type: err.type,
        );
        break;

      default:
        break;
    }

    handler.next(err);
  }

  String _extractErrorMessage(Response? response) {
    try {
      if (response?.data is Map) {
        return response?.data['message'] ?? 'Unknown server error';
      }
      return 'Unknown server error';
    } catch (_) {
      return 'Unknown server error';
    }
  }
}