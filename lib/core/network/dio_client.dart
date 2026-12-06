import 'package:dio/dio.dart';
import 'package:weather_foremost/core/config/api_config.dart';
import 'package:weather_foremost/core/network/api_interceptor.dart';

class DioClient {
  static Dio create({Interceptor? apiInterceptor, String? apiKey}) {
    Dio instance = Dio();
    apiInterceptor ??= ApiInterceptor(
      apiKey,
    ); // Defaults to apiConfig.apiKey if null

    instance.interceptors.add(apiInterceptor);
    BaseOptions options = instance.options;
    options.baseUrl = ApiConfig.apiURL;
    options.connectTimeout = ApiConfig.timeoutDuration;
    options.receiveTimeout = ApiConfig.receiveTimeout;
    options.sendTimeout = ApiConfig.sendTimeout;

    return instance;
  }
}
