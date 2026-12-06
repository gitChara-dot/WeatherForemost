

import 'package:dio/dio.dart';
import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/core/network/dio_exception_mapper.dart';
import 'package:weather_foremost/features/weather/data/models/city_suggestion_dto.dart';
import 'package:weather_foremost/features/weather/data/models/current_weather_dto.dart';

abstract interface class WeatherRemoteDataSource {
  Future<List<CitySuggestionDto>> searchCities(String query);
  Future<CurrentWeatherDto> getCurrentWeather(String locationKey);
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource{
  final Dio _dio;

  const WeatherRemoteDataSourceImpl(this._dio);

  @override
  Future<CurrentWeatherDto> getCurrentWeather(String locationKey) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>('/currentconditions/v1/$locationKey');
    } on DioException catch (e) {
      throw mapper(e);
    }

    final Object? rawData = response.data;
    if (rawData is! List<Object?>) {
      throw const ParsingException('Received response is not a list.');
    }
    if (rawData.isEmpty) {
      throw const ParsingException('Received response is empty.');
    }

    final Object? firstItem = rawData.first;
    if (firstItem is! Map<String, dynamic>) {
      throw const ParsingException('Received response does not contain a map.');
    }

    return CurrentWeatherDto.fromJson(firstItem);
  }

  @override
  Future<List<CitySuggestionDto>> searchCities(String query) async {
    final Response<Object?> response;
    try {
      response = await _dio.get<Object?>(
        '/locations/v1/cities/autocomplete',
        queryParameters: {'q': query},
      );
    } on DioException catch (e) {
      throw mapper(e);
    }

    final Object? rawData = response.data;
    if (rawData is! List<Object?>) {
      throw const ParsingException('Received response is not a list.');
    }

    final List<CitySuggestionDto> transformedData = [];
    for (final Object? item in rawData) {
      if (item is Map<String, dynamic>) {
        transformedData.add(CitySuggestionDto.fromJson(item));
      } else {
        throw const ParsingException(
          'At least one element of the list in the response was not a Map.',
        );
      }
    }
    return transformedData;
  }

}