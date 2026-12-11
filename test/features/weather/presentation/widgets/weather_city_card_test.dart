import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/weather_city_card.dart';

void main() {
  testWidgets('Displays city with all parameters available', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCityCard(
            city: TrackedCity(
              locationKey: '123',
              name: 'New York',
              description: 'Next Trip',
              currentWeather: CurrentWeather(
                weatherText: 'Sunny',
                iconCode: 5,
                observationTime: DateTime(2026, 1, 1, 16, 0),
                celsiusTemp: 25.6,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('New York'), findsOneWidget);
    expect(find.text('Next Trip'), findsOneWidget);
    expect(find.text('04:00 PM'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny), findsOneWidget);
  });
  testWidgets('Displays city with only showable weather fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCityCard(
            city: TrackedCity(
              locationKey: '123',
              name: 'New York',
              description: 'Next Trip',
              currentWeather: CurrentWeather(
                weatherText: 'Unknown',
                iconCode: 5,
                observationTime: DateTime(2026, 1, 1, 16, 0),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('New York'), findsOneWidget);
    expect(find.text('Next Trip'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny), findsOneWidget);
  });
  testWidgets('Displays city with "--:--" on null datetime', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCityCard(
            city: TrackedCity(
              locationKey: '123',
              name: 'New York',
              description: 'Next Trip',
              currentWeather: CurrentWeather(
                weatherText: 'Sunny',
                iconCode: 5,
                observationTime: null,
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('New York'), findsOneWidget);
    expect(find.text('Next Trip'), findsOneWidget);
    expect(find.text('--:--'), findsOneWidget);
    expect(find.byIcon(Icons.wb_sunny), findsOneWidget);
  });
}
