import 'package:equatable/equatable.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';

class TrackedCity extends Equatable {
  final String locationKey;
  final String name;
  final String description;
  final CurrentWeather currentWeather;

  const TrackedCity({
    required this.locationKey,
    required this.name,
    required this.description,
    required this.currentWeather,
  });

  @override
  List<Object?> get props => [locationKey, name, description, currentWeather];
}
