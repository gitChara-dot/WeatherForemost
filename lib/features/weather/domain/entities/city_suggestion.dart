import 'package:equatable/equatable.dart';

class CitySuggestion extends Equatable {
  final String locationKey;
  final String name;
  final String region;
  final String country;

  const CitySuggestion({
    required this.locationKey,
    required this.name,
    required this.region,
    required this.country,
  });

  @override
  List<Object?> get props => [locationKey, name, region, country];
}
