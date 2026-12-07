import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/data/datasources/weather_remote_data_source.dart';
import 'package:weather_foremost/features/weather/data/models/city_suggestion_dto.dart';
import 'package:weather_foremost/features/weather/data/models/current_weather_dto.dart';
import 'package:weather_foremost/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';

class MockWeatherRemoteDataSource extends Mock
    implements WeatherRemoteDataSource {}

void main() {
  late MockWeatherRemoteDataSource source;
  late WeatherRepository repository;

  setUp(() {
    source = MockWeatherRemoteDataSource();
    repository = WeatherRepositoryImpl(dataSource: source);
  });
  final errorCases = <(DataException, Failure)>[
    (const NetworkException(), const NetworkFailure()),
    (const RequestTimeoutException(), const RequestTimeoutFailure()),
    (const UnauthorizedException(), const UnauthorizedFailure()),
    (const BadRequestException(), const BadRequestFailure()),
    (const NotFoundException(), const NotFoundFailure()),
    (const RateLimitException(), const RateLimitFailure()),
    (const ServerException(), const ServerFailure()),
    (const ParsingException(), const ParsingFailure()),
    (const UnexpectedException(), const UnexpectedFailure()),
  ];

  group('.getCurrentWeather', () {
    test('Returns success when the dataSource succeeds', () async {
      const dto = CurrentWeatherDto(weatherText: 'Sunny');
      const dtoEntity = CurrentWeather(weatherText: 'Sunny');
      when(() => source.getCurrentWeather('123')).thenAnswer((_) async => dto);

      final result = await repository.getCurrentWeather('123');

      expect(result, const Success<CurrentWeather>(data: dtoEntity));
      verify(() => source.getCurrentWeather('123')).called(1);
    });
    for (final (exception, failure) in errorCases) {
      test(
        'Returns Error(${failure.runtimeType}) when source throws ${exception.runtimeType}',
        () async {
          when(() => source.getCurrentWeather('123')).thenThrow(exception);
          final result = await repository.getCurrentWeather('123');

          expect(result, Error<CurrentWeather>(failure: failure));
          verify(() => source.getCurrentWeather('123')).called(1);
        },
      );
    }
    test(
      'Returns Error(UnexpectedFailure) when source throws a non-DataException',
      () async {
        when(() => source.getCurrentWeather('123'))
            .thenThrow(Exception('boom!'));
        final result = await repository.getCurrentWeather('123');

        expect(
          result,
          const Error<CurrentWeather>(failure: UnexpectedFailure()),
        );
        verify(() => source.getCurrentWeather('123')).called(1);
      },
    );
  });

  group('.searchCities', () {
    test(
      'Returns Success with mapped entities when dataSource succeeds',
      () async {
        const dtos = [
          CitySuggestionDto(
            locationKey: '347936',
            name: 'Miami',
            region: 'Florida',
            country: 'United States',
          ),
        ];
        const expectedEntities = [
          CitySuggestion(
            locationKey: '347936',
            name: 'Miami',
            region: 'Florida',
            country: 'United States',
          ),
        ];
        when(() => source.searchCities('Mi')).thenAnswer((_) async => dtos);

        final result = await repository.searchCities('Mi');

        expect(
          result,
          const Success<List<CitySuggestion>>(data: expectedEntities),
        );
        verify(() => source.searchCities('Mi')).called(1);
      },
    );

    test(
      'Returns Success with empty list when dataSource returns []',
      () async {
        when(() => source.searchCities('Zzz'))
            .thenAnswer((_) async => const []);

        final result = await repository.searchCities('Zzz');

        expect(result, const Success<List<CitySuggestion>>(data: []));
        verify(() => source.searchCities('Zzz')).called(1);
      },
    );

    for (final (exception, failure) in errorCases) {
      test(
        'Returns Error(${failure.runtimeType}) when source throws ${exception.runtimeType}',
        () async {
          when(() => source.searchCities('Mi')).thenThrow(exception);

          final result = await repository.searchCities('Mi');

          expect(result, Error<List<CitySuggestion>>(failure: failure));
          verify(() => source.searchCities('Mi')).called(1);
        },
      );
    }

    test(
      'Returns Error(UnexpectedFailure) when source throws a non-DataException',
      () async {
        when(() => source.searchCities('Mi')).thenThrow(Exception('boom!'));

        final result = await repository.searchCities('Mi');

        expect(
          result,
          const Error<List<CitySuggestion>>(failure: UnexpectedFailure()),
        );
        verify(() => source.searchCities('Mi')).called(1);
      },
    );
  });
}
