import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_cubit.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_state.dart';
import 'package:weather_foremost/features/weather/presentation/widgets/add_city_bottom_sheet.dart';

class MockCitySearchCubit extends MockCubit<CitySearchState>
    implements CitySearchCubit;
void main() {
  final List<Failure> errorCases = [
    const NetworkFailure(),
    const RequestTimeoutFailure(),
    const UnauthorizedFailure(),
    const BadRequestFailure(),
    const NotFoundFailure(),
    const RateLimitFailure(),
    const ServerFailure(),
    const ParsingFailure(),
    const UnexpectedFailure(),
  ];

  late MockCitySearchCubit cubit;
  setUp(() {
    cubit = MockCitySearchCubit();
  });
  testWidgets('Save button is disabled on start', (WidgetTester tester) async {
    when(() => cubit.state).thenReturn(const CitySearchInitial());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<CitySearchCubit>.value(
          value: cubit,
          child: Scaffold(
            body: AddCityBottomSheet(onSave: (city, description) {}),
          ),
        ),
      ),
    );

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));

    expect(button.onPressed, null);
  });
  testWidgets(
    'Tapping a suggestion fills the input, enables the button and it saves the city correctly.',
    (WidgetTester tester) async {
      CitySuggestion suggested = CitySuggestion(
        locationKey: '.',
        name: 'Miami',
        region: '.',
        country: '.',
      );
      when(() => cubit.state)
          .thenReturn(CitySearchLoaded(suggestions: [suggested]));
      CitySuggestion? savedCity;
      String? savedDescription;
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CitySearchCubit>.value(
            value: cubit,
            child: Scaffold(
              body: AddCityBottomSheet(
                onSave: (city, desc) {
                  savedCity = city;
                  savedDescription = desc;
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(ListTile));
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller?.text,
        "Miami",
      );
      final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      expect(button.onPressed, isNotNull);
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(savedCity, suggested);
      expect(savedDescription, '');
    },
  );

  for (final Failure f in errorCases) {
    testWidgets('On ${f.runtimeType}, display the message', (
      WidgetTester tester,
    ) async {
      when(() => cubit.state).thenReturn(CitySearchError(failure: f));
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<CitySearchCubit>.value(
            value: cubit,
            child: Scaffold(
              body: AddCityBottomSheet(onSave: (city, description) {}),
            ),
          ),
        ),
      );

      expect(find.text(f.message), findsOneWidget);
    });
  }
}
