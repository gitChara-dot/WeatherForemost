import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/core/utils/json_parse_extension.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';

final class CitySuggestionDto {
  final String locationKey;
  final String name;
  final String region;
  final String country;

  const CitySuggestionDto({
    required this.locationKey,
    required this.name,
    required this.region,
    required this.country,
  });

  factory CitySuggestionDto.fromJson(Map<String, dynamic> json) {
    final String? locationKey = json.getValue<String>(['Key']);
    final String? name = json.getValue<String>(['LocalizedName']);
    final String region =
        json.getValue<String>(['AdministrativeArea', 'LocalizedName']) ?? '';
    final String country =
        json.getValue<String>(['Country', 'LocalizedName']) ?? '';

    if (locationKey == null ||
        locationKey.trim().isEmpty ||
        name == null ||
        name.trim().isEmpty) {
      throw const ParsingException(
        'One or more required fields were missing or empty in city response.',
      );
    }

    return CitySuggestionDto(
      locationKey: locationKey,
      name: name,
      region: region,
      country: country,
    );
  }

  CitySuggestion toEntity() {
    return CitySuggestion(
      locationKey: locationKey,
      name: name,
      region: region,
      country: country,
    );
  }
}
