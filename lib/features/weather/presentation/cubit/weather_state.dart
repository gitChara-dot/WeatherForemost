import 'package:equatable/equatable.dart';
import 'package:weather_foremost/core/error/failures.dart';
import 'package:weather_foremost/features/weather/domain/entities/tracked_city.dart';

sealed class WeatherState extends Equatable {
  final List<TrackedCity> cities;
  const WeatherState({required this.cities});
  @override
  List<Object?> get props => [cities];
}

class WeatherInitial extends WeatherState {
  const WeatherInitial({super.cities = const []});
}

class WeatherLoading extends WeatherState {
  const WeatherLoading({required super.cities});
}

class WeatherLoaded extends WeatherState {
  const WeatherLoaded({required super.cities});

  @override
  List<Object?> get props => [cities];
}

class WeatherError extends WeatherState {
  final Failure failure;
  const WeatherError({required super.cities, required this.failure});

  @override
  List<Object?> get props => [cities, failure];
}
