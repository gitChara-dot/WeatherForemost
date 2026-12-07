import 'package:flutter_test/flutter_test.dart';
import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';

void main() {
  const validIsoTime = '2026-06-06T14:11:00-04:00';

  Map<String, dynamic> makeValidWeatherJson() {
    return {
      'WeatherIcon': 7,
      'WeatherText': 'Cloudy',
      'LocalObservationDateTime': validIsoTime,
      'Temperature': <String, dynamic>{
        'Metric': <String, dynamic>{
          'Value': 13.9,
          'Unit': 'C',
        },
      },
    };
  }

  group('CurrentWeatherDto.fromJson', () {
    test('parses a valid map correctly with all fields present', () {
      final json = makeValidWeatherJson();

      final dto = CurrentWeatherDto.fromJson(json);

      expect(dto.weatherIcon, 7);
      expect(dto.weatherText, 'Cloudy');
      expect(dto.observationTime, DateTime.parse(validIsoTime));
      expect(dto.celsiusTemp, 13.9);
    });

    test('parses safely when one field is missing and applies default', () {
      final json = makeValidWeatherJson();
      json.remove('WeatherText');

      final dto = CurrentWeatherDto.fromJson(json);

      expect(dto.weatherIcon, 7);
      expect(dto.weatherText, 'Unknown');
      expect(dto.observationTime, DateTime.parse(validIsoTime));
      expect(dto.celsiusTemp, 13.9);
    });

    test('converts whole-number int temperature safely to double', () {
      final json = makeValidWeatherJson();
      json['Temperature']['Metric']['Value'] = 25;

      final dto = CurrentWeatherDto.fromJson(json);

      expect(dto.celsiusTemp, 25.0);
      expect(dto.celsiusTemp, isA<double>());
    });

    test('falls back safely when one or more fields have incorrect types', () {
      final json = makeValidWeatherJson();
      json['WeatherIcon'] = 'not-an-int';
      json['Temperature']['Metric']['Value'] = 'twenty';

      final dto = CurrentWeatherDto.fromJson(json);

      expect(dto.weatherIcon, isNull);
      expect(dto.celsiusTemp, isNull);
      expect(dto.weatherText, 'Cloudy');
      expect(dto.observationTime, DateTime.parse(validIsoTime));
    });

    test('throws ParsingException when all fields are missing', () {
      final Map<String, dynamic> emptyJson = {};

      expect(
        () => CurrentWeatherDto.fromJson(emptyJson),
        throwsA(isA<ParsingException>()),
      );
    });

    test('throws ParsingException when all fields have incorrect types', () {
      final Map<String, dynamic> badTypesJson = {
        'WeatherIcon': 'sunny',
        'WeatherText': 404,
        'LocalObservationDateTime': 123456,
        'Temperature': 'hot',
      };

      expect(
        () => CurrentWeatherDto.fromJson(badTypesJson),
        throwsA(isA<ParsingException>()),
      );
    });

    test('sets observationTime to null when date string is malformed', () {
      final json = makeValidWeatherJson();
      json['LocalObservationDateTime'] = 'not-a-valid-date';

      final dto = CurrentWeatherDto.fromJson(json);

      expect(dto.observationTime, isNull);
      expect(dto.weatherIcon, 7);
      expect(dto.weatherText, 'Cloudy');
    });

    test('sets celsiusTemp to null when nested Temperature map is null', () {
      final json = makeValidWeatherJson();
      json['Temperature'] = null;

      final dto = CurrentWeatherDto.fromJson(json);

      expect(dto.celsiusTemp, isNull);
      expect(dto.weatherIcon, 7);
      expect(dto.weatherText, 'Cloudy');
    });
  });

  group('CurrentWeatherDto.toEntity', () {
    test('converts a valid DTO into an equivalent CurrentWeather entity', () {
      final parsedTime = DateTime.parse(validIsoTime);
      final dto = CurrentWeatherDto(
        weatherIcon: 7,
        weatherText: 'Cloudy',
        observationTime: parsedTime,
        celsiusTemp: 13.9,
      );

      final entity = dto.toEntity();

      expect(
        entity,
        CurrentWeather(
          iconCode: 7,
          weatherText: 'Cloudy',
          observationTime: parsedTime,
          celsiusTemp: 13.9,
        ),
      );
    });
  });
}
