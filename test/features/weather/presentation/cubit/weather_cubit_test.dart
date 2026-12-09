import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_state.dart';

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherRepository repository;

  setUp(() {
    repository = MockWeatherRepository();
  });

  TrackedCity getCityModelA({String? description}) {
    return TrackedCity(
      locationKey: '123',
      name: 'New York',
      description: description ?? 'example',
      currentWeather: CurrentWeather(weatherText: 'Sunny'),
    );
  }

  TrackedCity getCityModelB() {
    return TrackedCity(
      locationKey: '456',
      name: 'Los Angeles',
      description: 'example',
      currentWeather: CurrentWeather(weatherText: 'Cloudy'),
    );
  }

  CitySuggestion getCitySuggestionA() {
    return CitySuggestion(
      locationKey: '123',
      name: 'New York',
      region: 'New York',
      country: 'United States',
    );
  }

  CitySuggestion getCitySuggestionB() {
    return CitySuggestion(
      locationKey: '456',
      name: 'Los Angeles',
      region: 'Los Angeles',
      country: 'United States',
    );
  }

  group('.addCity()', () {
    blocTest<WeatherCubit, WeatherState>(
      'Adding a new city to an empty city list succeeds. City parameters match CityModelA.',
      build: () => WeatherCubit(repo: repository),
      setUp: () {
        when(() => repository.getCurrentWeather('123')).thenAnswer(
          (_) async =>
              const Success(data: CurrentWeather(weatherText: 'Sunny')),
        );
      },
      act: (bloc) =>
          bloc.addCity(city: getCitySuggestionA(), description: 'example'),
      expect: () => [
        const WeatherLoading(cities: []),
        WeatherLoaded(cities: [getCityModelA()]),
      ],
      verify: (_) {
        verify(() => repository.getCurrentWeather('123')).called(1);
      },
    );
    blocTest<WeatherCubit, WeatherState>(
      'Adding a new city to a non-empty city list succeeds. City parameters match CityModelB.',
      build: () => WeatherCubit(repo: repository),
      setUp: () {
        when(() => repository.getCurrentWeather('456')).thenAnswer(
          (_) async =>
              const Success(data: CurrentWeather(weatherText: 'Cloudy')),
        );
      },
      seed: () => WeatherLoaded(cities: [getCityModelA()]),
      act: (bloc) =>
          bloc.addCity(city: getCitySuggestionB(), description: 'example'),
      expect: () => [
        WeatherLoading(cities: [getCityModelA()]),
        WeatherLoaded(cities: [getCityModelA(), getCityModelB()]),
      ],
      verify: (_) {
        verify(() => repository.getCurrentWeather('456')).called(1);
      },
    );
    blocTest<WeatherCubit, WeatherState>(
      'Adding a duplicate city on a single element list succeeds and overwrites previous data.',
      build: () => WeatherCubit(repo: repository),
      setUp: () {
        when(() => repository.getCurrentWeather('123')).thenAnswer(
          (_) async =>
              const Success(data: CurrentWeather(weatherText: 'Sunny')),
        );
      },
      seed: () => WeatherLoaded(
        cities: [getCityModelA(description: 'I want to go here')],
      ),
      act: (bloc) => bloc.addCity(
        city: getCitySuggestionA(),
        description: 'I already went!',
      ),
      expect: () => [
        WeatherLoading(
          cities: [getCityModelA(description: 'I want to go here')],
        ),
        WeatherLoaded(cities: [getCityModelA(description: 'I already went!')]),
      ],
      verify: (_) {
        verify(() => repository.getCurrentWeather('123')).called(1);
      },
    );
    blocTest<WeatherCubit, WeatherState>(
      'Adding a duplicate city on a multiple element list succeeds and overwrites previous data. '
      'New data goes into the last position of the list.',
      build: () => WeatherCubit(repo: repository),
      setUp: () {
        when(() => repository.getCurrentWeather('123')).thenAnswer(
          (_) async =>
              const Success(data: CurrentWeather(weatherText: 'Sunny')),
        );
      },
      seed: () => WeatherLoaded(
        cities: [
          getCityModelA(description: 'I want to go here'),
          getCityModelB(),
        ],
      ),
      act: (bloc) => bloc.addCity(
        city: getCitySuggestionA(),
        description: 'I already went!',
      ),
      expect: () => [
        WeatherLoading(
          cities: [
            getCityModelA(description: 'I want to go here'),
            getCityModelB(),
          ],
        ),
        WeatherLoaded(
          cities: [
            getCityModelB(),
            getCityModelA(description: 'I already went!'),
          ],
        ),
      ],
      verify: (_) {
        verify(() => repository.getCurrentWeather('123')).called(1);
      },
    );
    blocTest<WeatherCubit, WeatherState>(
      'Attempting to add a new city to an empty list returns NetworkFailure.',
      build: () => WeatherCubit(repo: repository),
      setUp: () {
        when(() => repository.getCurrentWeather('123'))
            .thenAnswer((_) async => const Error(failure: NetworkFailure()));
      },
      act: (bloc) =>
          bloc.addCity(city: getCitySuggestionA(), description: 'example'),
      expect: () => const [
        WeatherLoading(cities: []),
        WeatherError(cities: [], failure: NetworkFailure()),
      ],
      verify: (_) {
        verify(() => repository.getCurrentWeather('123')).called(1);
      },
    );
    blocTest<WeatherCubit, WeatherState>(
      'Attempting to add a new city to a non-empty list returns NetworkFailure '
      'while preserving the original list.',
      build: () => WeatherCubit(repo: repository),
      setUp: () {
        when(() => repository.getCurrentWeather('456'))
            .thenAnswer((_) async => const Error(failure: NetworkFailure()));
      },
      seed: () => WeatherLoaded(cities: [getCityModelA()]),
      act: (bloc) =>
          bloc.addCity(city: getCitySuggestionB(), description: 'example'),
      expect: () => [
        WeatherLoading(cities: [getCityModelA()]),
        WeatherError(
          cities: [getCityModelA()],
          failure: const NetworkFailure(),
        ),
      ],
      verify: (_) {
        verify(() => repository.getCurrentWeather('456')).called(1);
      },
    );
  });
}
