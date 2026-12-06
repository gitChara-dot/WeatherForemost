import 'package:dio/dio.dart';
import 'package:weather_foremost/core/config/api_config.dart';
import 'package:weather_foremost/core/error/exceptions.dart';

class ApiInterceptor extends Interceptor {
  final String apiKey;
  ApiInterceptor([String? key]) : apiKey = key ?? ApiConfig.apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (apiKey.trim().isEmpty) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: UnauthorizedException("API Key not found.", 401),
        ),
      );
      return;
    }
    options.headers['Authorization'] = 'Bearer $apiKey';
    handler.next(options);
  }
}
