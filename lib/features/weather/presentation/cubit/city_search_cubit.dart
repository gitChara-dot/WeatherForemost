import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather_foremost/core/error/result.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';
import 'package:weather_foremost/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_foremost/features/weather/presentation/cubit/city_search_state.dart';

class CitySearchCubit extends Cubit<CitySearchState> {
  Timer? _debounce;
  final WeatherRepository repo;
  final Duration debounceDuration;
  CitySearchCubit({
    required this.repo,
    this.debounceDuration = const Duration(milliseconds: 500),
  }) : super(const CitySearchInitial());

  void onQueryChange(String query) {
    _debounce?.cancel();

    if (query.trim().length <= 1) {
      emit(const CitySearchInitial());
      return;
    }

    _debounce = Timer(debounceDuration, () {
      _performSearch(query.trim());
    });

    emit(const CitySearchLoading());
  }

  Future<void> _performSearch(String query) async {
    query = query.trim();

    Result<List<CitySuggestion>> suggestions = await repo.searchCities(query);
    if (isClosed) {
      return;
    }
    switch (suggestions) {
      case Success<List<CitySuggestion>>():
        emit(CitySearchLoaded(suggestions: suggestions.data));
      case Error<List<CitySuggestion>>():
        emit(CitySearchError(failure: suggestions.failure));
    }
  }

  void clear() {
    _debounce?.cancel();
    emit(CitySearchInitial());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
