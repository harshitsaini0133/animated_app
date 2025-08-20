import 'package:dio/dio.dart';
import '../app_config.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late Dio _dio;

  Future<void> initialize() async {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: Duration(milliseconds: AppConfig.connectionTimeout),
      receiveTimeout: Duration(milliseconds: AppConfig.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add logging interceptor for development
    if (AppConfig.environment == Environment.development) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print(obj),
      ));
    }

    // Add auth interceptor
    _dio.interceptors.add(AuthInterceptor());
  }

  Dio get dio => _dio;
}

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Add auth token if available
    // final token = await getAuthToken();
    // if (token != null) {
    //   options.headers['Authorization'] = 'Bearer $token';
    // }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        err = err.copyWith(
          error: 'Connection timeout. Please check your internet connection.',
        );
        break;
      case DioExceptionType.badResponse:
        switch (err.response?.statusCode) {
          case 401:
            err = err.copyWith(error: 'Unauthorized. Please login again.');
            break;
          case 403:
            err = err.copyWith(error: 'Access forbidden.');
            break;
          case 404:
            err = err.copyWith(error: 'Resource not found.');
            break;
          case 500:
            err = err.copyWith(error: 'Server error. Please try again later.');
            break;
          default:
            err = err.copyWith(error: 'Something went wrong.');
        }
        break;
      case DioExceptionType.cancel:
        err = err.copyWith(error: 'Request cancelled.');
        break;
      default:
        err = err.copyWith(error: 'Network error. Please check your connection.');
    }
    handler.next(err);
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message';
} 