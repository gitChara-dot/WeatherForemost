import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_state.dart';
import 'package:weather_foremost/features/weather/presentation/pages/cities_page.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/add_city_bottom_sheet.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/no_data_found_widget.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/weather_city_card.dart';

class MockWeatherCubit extends MockCubit<WeatherState>
    implements WeatherCubit {}

class MockWeatherRepository extends Mock implements WeatherRepository {}

void main() {
  late MockWeatherCubit mockCubit;
  late MockWeatherRepository mockRepository;

  final cityA = TrackedCity(
    locationKey: '123',
    name: 'New York',
    description: 'Next trip',
    currentWeather: CurrentWeather(
      weatherText: 'Sunny',
      iconCode: 2,
      observationTime: DateTime(2026, 1, 1, 11, 0),
      celsiusTemp: 22.0,
    ),
  );

  final cityB = TrackedCity(
    locationKey: '456',
    name: 'Los Angeles',
    description: 'Favorite coast',
    currentWeather: CurrentWeather(
      weatherText: 'Cloudy',
      iconCode: 7,
      observationTime: DateTime(2026, 1, 1, 16, 30),
      celsiusTemp: 19.5,
    ),
  );

  Widget buildSubject() {
    return MaterialApp(
      home: RepositoryProvider<WeatherRepository>.value(
        value: mockRepository,
        child: BlocProvider<WeatherCubit>.value(
          value: mockCubit,
          child: const CitiesPage(),
        ),
      ),
    );
  }

  setUp(() {
    mockCubit = MockWeatherCubit();
    mockRepository = MockWeatherRepository();
  });

  group('CitiesPage', () {
    testWidgets('shows NoDataFoundWidget on WeatherInitial', (tester) async {
      when(() => mockCubit.state).thenReturn(const WeatherInitial());

      await tester.pumpWidget(buildSubject());

      expect(find.byType(NoDataFoundWidget), findsOneWidget);
      expect(find.text('No data Found'), findsOneWidget);
      expect(find.byType(WeatherCityCard), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets(
      'shows LinearProgressIndicator and empty view on WeatherLoading with no cities',
      (tester) async {
        when(() => mockCubit.state)
            .thenReturn(const WeatherLoading(cities: []));

        await tester.pumpWidget(buildSubject());
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.byType(NoDataFoundWidget), findsOneWidget);
      },
    );

    testWidgets(
      'preserves existing city cards while showing LinearProgressIndicator on WeatherLoading',
      (tester) async {
        when(() => mockCubit.state).thenReturn(WeatherLoading(cities: [cityA]));

        await tester.pumpWidget(buildSubject());
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.byType(WeatherCityCard), findsOneWidget);
        expect(find.text('New York'), findsOneWidget);
        expect(find.byType(NoDataFoundWidget), findsNothing);
      },
    );

    testWidgets('renders dynamic list of WeatherCityCards on WeatherLoaded', (
      tester,
    ) async {
      when(() => mockCubit.state)
          .thenReturn(WeatherLoaded(cities: [cityA, cityB]));

      await tester.pumpWidget(buildSubject());

      expect(find.byType(WeatherCityCard), findsNWidgets(2));
      expect(find.text('New York'), findsOneWidget);
      expect(find.text('Next trip'), findsOneWidget);
      expect(find.text('11:00 AM'), findsOneWidget);
      expect(find.text('Los Angeles'), findsOneWidget);
      expect(find.text('Favorite coast'), findsOneWidget);
      expect(find.text('04:30 PM'), findsOneWidget);
      expect(find.byType(NoDataFoundWidget), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets(
      'displays error SnackBar on WeatherError while preserving existing cities',
      (tester) async {
        const failure = NetworkFailure();
        whenListen(
          mockCubit,
          Stream<WeatherState>.fromIterable([
            WeatherError(cities: [cityA], failure: failure),
          ]),
          initialState: WeatherLoaded(cities: [cityA]),
        );

        await tester.pumpWidget(buildSubject());
        await tester.pump();

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text(failure.message), findsOneWidget);
        expect(find.byType(WeatherCityCard), findsOneWidget);
        expect(find.text('New York'), findsOneWidget);
      },
    );

    testWidgets('tapping FAB opens AddCityBottomSheet modal', (tester) async {
      when(() => mockCubit.state).thenReturn(const WeatherInitial());

      await tester.pumpWidget(buildSubject());
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(AddCityBottomSheet), findsOneWidget);
      expect(find.text('Add City'), findsOneWidget);
      expect(find.text('Save City'), findsOneWidget);
    });
  });
}
