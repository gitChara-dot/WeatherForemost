import 'package:equatable/equatable.dart';

class CurrentWeather extends Equatable {
  final int? iconCode;
  final String weatherText;
  final DateTime? observationTime;
  final double? celsiusTemp;

  const CurrentWeather({
    this.iconCode,
    required this.weatherText,
    this.observationTime,
    this.celsiusTemp,
  });

  @override
  List<Object?> get props => [
    iconCode,
    weatherText,
    observationTime,
    celsiusTemp,
  ];
}
