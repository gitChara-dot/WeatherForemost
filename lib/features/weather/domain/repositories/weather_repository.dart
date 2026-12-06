
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';

abstract interface class WeatherRepository {
  Future<Result<List<CitySuggestion>>> searchCities(String query);
  Future<Result<CurrentWeather>> getCurrentWeather(String locationKey);
}

