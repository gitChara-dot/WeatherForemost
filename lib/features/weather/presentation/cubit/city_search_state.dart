import 'package:equatable/equatable.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';

sealed class CitySearchState extends Equatable {
  const CitySearchState();

  @override
  List<Object?> get props => [];
}

class CitySearchInitial extends CitySearchState {
  const CitySearchInitial();
}

class CitySearchLoading extends CitySearchState {
  const CitySearchLoading();
}

class CitySearchLoaded extends CitySearchState {
  final List<CitySuggestion> suggestions;
  const CitySearchLoaded({required this.suggestions});

  @override
  List<Object?> get props => [suggestions];
}

class CitySearchError extends CitySearchState {
  final Failure failure;
  const CitySearchError({required this.failure});

  @override
  List<Object?> get props => [failure];
}
