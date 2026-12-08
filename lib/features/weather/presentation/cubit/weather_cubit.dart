import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/weather_search_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  final WeatherRepository repo;
  WeatherCubit({required this.repo}) : super(const WeatherInitial());

  Future<void> addCity({
    required CitySuggestion city,
    required String description,
  }) async {
    emit(WeatherLoading(cities: state.cities));
    final Result<CurrentWeather> weather = await repo.getCurrentWeather(
      city.locationKey,
    );
    if (isClosed) {
      return;
    }

    switch (weather) {
      case Success<CurrentWeather>():
        TrackedCity newCity = TrackedCity(
          locationKey: city.locationKey,
          name: city.name,
          description: description,
          currentWeather: weather.data,
        );
        List<TrackedCity> newList = state.cities;
        if (_isDuplicate(city.locationKey)) {
          newList = _returnListWithoutCity(city.locationKey);
        }

        emit(WeatherLoaded(cities: [...newList, newCity]));
      case Error<CurrentWeather>():
        emit(WeatherError(cities: state.cities, failure: weather.failure));
    }
  }

  bool _isDuplicate(String locationKey) {
    if (state.cities.any(((element) => element.locationKey == locationKey))) {
      return true;
    }
    return false;
  }

  List<TrackedCity> _returnListWithoutCity(String locationKey) {
    return state.cities
        .where(((element) => locationKey != element.locationKey))
        .toList();
  }

  void removeCityAndEmit(String locationKey) {
    List<TrackedCity> list = _returnListWithoutCity(locationKey);
    if (list.isEmpty) {
      emit(WeatherInitial());
      return;
    }
    emit(WeatherLoaded(cities: list));
  }
}
