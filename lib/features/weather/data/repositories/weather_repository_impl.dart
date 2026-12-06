import 'package:weather_foremost/core/error/data_exception_to_failure.dart';
import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_foremost/features/weather/data/models/city_suggestion_dto.dart';
import 'package:weather_foremost/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource dataSource;
  const WeatherRepositoryImpl({required this.dataSource});

  @override
  Future<Result<CurrentWeather>> getCurrentWeather(String locationKey) async {
    CurrentWeatherDto weatherDto;
    try {
      weatherDto = await dataSource.getCurrentWeather(locationKey);
      Result<CurrentWeather> success = Success<CurrentWeather>(
        data: weatherDto.toEntity(),
      );
      return success;
    } on DataException catch (e) {
      Failure f = mapDataExceptionToFailure(e);
      return Error<CurrentWeather>(failure: f);
    } catch (_) {
      return const Error(failure: UnexpectedFailure());
    }
  }

  @override
  Future<Result<List<CitySuggestion>>> searchCities(String query) async {
    List<CitySuggestionDto> citiesDto;
    List<CitySuggestion> cities = [];
    try {
      citiesDto = await dataSource.searchCities(query);
      for (CitySuggestionDto data in citiesDto) {
        cities.add(data.toEntity());
      }
      return Success<List<CitySuggestion>>(data: cities);
    } on DataException catch (e) {
      Failure f = mapDataExceptionToFailure(e);
      return Error<List<CitySuggestion>>(failure: f);
    } catch (_) {
      return const Error(failure: UnexpectedFailure());
    }
  }
}
