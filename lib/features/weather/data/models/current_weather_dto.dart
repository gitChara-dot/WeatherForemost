import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/core/utils/json_parse_extension.dart';
import 'package:weather_foremost/features/weather/domain/entities/current_weather.dart';

final class CurrentWeatherDto {
  final int? weatherIcon;
  final String weatherText;
  final DateTime? observationTime;
  final double? celsiusTemp;

  const CurrentWeatherDto({
    this.weatherIcon,
    required this.weatherText,
    this.observationTime,
    this.celsiusTemp,
  });

  factory CurrentWeatherDto.fromJson(Map<String, dynamic> json) {
    int? weatherIcon = json.getValue<int>(['WeatherIcon']);
    String? weatherText = json.getValue<String>(['WeatherText']) ?? '';
    String? timeString =
        json.getValue<String>(['LocalObservationDateTime']) ?? '';
    double? celsiusTemp = json.getValue<double>([
      'Temperature',
      'Metric',
      'Value',
    ]);
    if ((weatherIcon == null || weatherIcon < 0) &&
        (weatherText.trim().isEmpty) &&
        (timeString.trim().isEmpty) &&
        (celsiusTemp == null)) {
      throw ParsingException("No useful field was found.");
    }
    DateTime? observationTime;
    if (timeString.isNotEmpty) {
      observationTime = DateTime.tryParse(timeString);
    }

    if (weatherText.trim().isEmpty) {
      weatherText = "Unknown";
    }

    return CurrentWeatherDto(
      weatherText: weatherText,
      weatherIcon: weatherIcon,
      observationTime: observationTime,
      celsiusTemp: celsiusTemp,
    );
  }

  CurrentWeather toEntity() {
    return CurrentWeather(
      weatherText: weatherText,
      iconCode: weatherIcon,
      observationTime: observationTime,
      celsiusTemp: celsiusTemp,
    );
  }
}
