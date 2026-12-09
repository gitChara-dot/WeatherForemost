import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_state.dart';

class MockRepository extends Mock implements WeatherRepository {}

void main() {
  late MockRepository repository;

  setUp(() {
    repository = MockRepository();
  });

  CitySuggestion getCitySuggestionA() {
    return CitySuggestion(
      locationKey: '123',
      name: 'Miami',
      region: '',
      country: 'United States',
    );
  }

  CitySuggestion getCitySuggestionB() {
    return CitySuggestion(
      locationKey: '456',
      name: 'Manchester',
      region: '',
      country: 'United States',
    );
  }

  group('.onQueryChange()', () {
    blocTest<CitySearchCubit, CitySearchState>(
      'Query with real length <= 1 returns and emits initial state',
      build: () => CitySearchCubit(repo: repository),
      act: (bloc) => bloc.onQueryChange('a'),
      verify: (_) => {verifyNever(() => repository.searchCities('a'))},
      expect: () => [CitySearchInitial()],
    );
    blocTest<CitySearchCubit, CitySearchState>(
      'Query with length >= 2 succeeds and emits Loading and Loaded state',
      build: () =>
          CitySearchCubit(repo: repository, debounceDuration: Duration.zero),
      act: (bloc) => bloc.onQueryChange('Mi'),
      setUp: () {
        when(() => repository.searchCities('Mi')).thenAnswer(
          (_) async =>
              Success(data: [getCitySuggestionA(), getCitySuggestionB()]),
        );
      },
      wait: Duration(milliseconds: 10),
      expect: () => [
        CitySearchLoading(),
        CitySearchLoaded(
          suggestions: [getCitySuggestionA(), getCitySuggestionB()],
        ),
      ],
      verify: (_) => {verify(() => repository.searchCities('Mi')).called(1)},
    );
    blocTest<CitySearchCubit, CitySearchState>(
      'Query with length >= 2 fails with NetworkFailure and emits Loading and Error state',
      build: () =>
          CitySearchCubit(repo: repository, debounceDuration: Duration.zero),
      act: (bloc) => bloc.onQueryChange('Mi'),
      setUp: () {
        when(() => repository.searchCities('Mi'))
            .thenAnswer((_) async => Error(failure: NetworkFailure()));
      },
      wait: Duration(milliseconds: 10),
      expect: () => [
        CitySearchLoading(),
        CitySearchError(failure: NetworkFailure()),
      ],
      verify: (_) => {verify(() => repository.searchCities('Mi')).called(1)},
    );
    blocTest<CitySearchCubit, CitySearchState>(
      'Rapid consecutive queries before the Debounce duration and timer expire only responds the last call with Success',
      build: () => CitySearchCubit(
        repo: repository,
        debounceDuration: Duration(milliseconds: 30),
      ),
      act: (bloc) {
        bloc.onQueryChange('Mi');
        bloc.onQueryChange('Mia');
      },

      setUp: () {
        when(() => repository.searchCities('Mia')).thenAnswer(
          (_) async =>
              Success(data: [getCitySuggestionA(), getCitySuggestionB()]),
        );
      },
      wait: Duration(milliseconds: 60), // Duration should be greater than debounce duration, but 2x is a safe spot
      // Since onQueryChange emits Loading(), 2 consecutive calls emits Loading twice and the last one is ignored
      // due to the states being equal.
      expect: () => [
        CitySearchLoading(),
        CitySearchLoaded(
          suggestions: [getCitySuggestionA(), getCitySuggestionB()],
        ),
      ],
      verify: (_) {
        verifyNever(() => repository.searchCities('Mi'));
        verify(() => repository.searchCities('Mia')).called(1);
      },
    );
  });

  group('.clear()', () {
    blocTest<CitySearchCubit, CitySearchState>(
      'Clear cancels existing timer and emits',
      build: () => CitySearchCubit(
        repo: repository,
        debounceDuration: Duration(milliseconds: 50),
      ),
      act: (bloc) {
        bloc.onQueryChange('Mia');
        bloc.clear();
      },
      wait: Duration(milliseconds: 100), // Before debounce duration
      expect: () => [CitySearchLoading(), CitySearchInitial()],
      verify: (_) => {verifyNever(() => repository.searchCities('Mia'))},
    );
  });
}
