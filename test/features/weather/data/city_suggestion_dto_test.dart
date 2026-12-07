import 'package:flutter_test/flutter_test.dart';
import 'package:weather_foremost/core/error/exceptions.dart';
import 'package:weather_foremost/features/weather/data/models/city_suggestion_dto.dart';
import 'package:weather_foremost/features/weather/domain/entities/city_suggestion.dart';

void main() {
  Map<String, dynamic> makeValidJson() {
    return {
      'Key': '312',
      'LocalizedName': 'New York',
      'AdministrativeArea': <String, dynamic>{'LocalizedName': 'Manhattan'},
      'Country': <String, dynamic>{'LocalizedName': 'United States'},
    };
  }

  CitySuggestionDto makeValidDto() {
    return CitySuggestionDto(
      locationKey: '300',
      name: 'New York',
      region: 'Manhattan',
      country: 'United States',
    );
  }

  CitySuggestion makeValidSuggestion() {
    return const CitySuggestion(
      locationKey: '300',
      name: 'New York',
      region: 'Manhattan',
      country: 'United States',
    );
  }

  group('.fromJson', () {
    test("Parse a valid map correctly with every field possible", () {
      final json = makeValidJson();

      final dto = CitySuggestionDto.fromJson(json);

      expect(dto.locationKey, '312');
      expect(dto.name, 'New York');
      expect(dto.region, 'Manhattan');
      expect(dto.country, 'United States');
    });
    test("Parse a valid map correctly with only crucial fields", () {
      final json = makeValidJson();
      json.remove('AdministrativeArea');
      json.remove('Country');

      final dto = CitySuggestionDto.fromJson(json);

      expect(dto.locationKey, '312');
      expect(dto.name, 'New York');
      expect(dto.region, '');
      expect(dto.country, '');
    });
    test("Try to parse a json without 'Key' crucial field", () {
      final json = makeValidJson();
      json.remove('Key');

      expect(
        () => CitySuggestionDto.fromJson(json),
        throwsA(isA<ParsingException>()),
      );
    });
    test("Try to parse a json without 'LocalizedName' crucial field", () {
      final json = makeValidJson();
      json.remove('LocalizedName');

      expect(
        () => CitySuggestionDto.fromJson(json),
        throwsA(isA<ParsingException>()),
      );
    });
    test('Try to parse a json without both crucial fields', () {
      final json = makeValidJson();
      json.remove('Key');
      json.remove('LocalizedName');

      expect(
        () => CitySuggestionDto.fromJson(json),
        throwsA(isA<ParsingException>()),
      );
    });
    test(
      'Try to parse a json with incorrect typing on a non-crucial field',
      () {
        final json = makeValidJson();
        json['AdministrativeArea']['LocalizedName'] = 300;

        final dto = CitySuggestionDto.fromJson(json);

        expect(dto.locationKey, '312');
        expect(dto.name, 'New York');
        expect(dto.region, '');
        expect(dto.country, 'United States');
      },
    );
    test('Try to parse a json with incorrect typing on multiple non-crucial fields', () {
      final json = makeValidJson();
      json['AdministrativeArea']['LocalizedName'] = 300;
      json['Country']['LocalizedName'] = 350;

      final dto = CitySuggestionDto.fromJson(json);

      expect(dto.locationKey, '312');
      expect(dto.name, 'New York');
      expect(dto.region, '');
      expect(dto.country, '');
    });
    test('Try to parse a json with incorrect typing on a crucial field', () {
      final json = makeValidJson();
      json['Key'] = 300;

      expect(
        () => CitySuggestionDto.fromJson(json),
        throwsA(isA<ParsingException>()),
      );
    });

    test(
      'Try to parse a json with incorrect typing on every crucial field',
      () {
        final json = makeValidJson();
        json['Key'] = 300;
        json['LocalizedName'] = 320;

        expect(
          () => CitySuggestionDto.fromJson(json),
          throwsA(isA<ParsingException>()),
        );
      },
    );

    test('Throws ParsingException when crucial field is whitespace only', () {
      final json = makeValidJson();
      json['Key'] = '   ';

      expect(
        () => CitySuggestionDto.fromJson(json),
        throwsA(isA<ParsingException>()),
      );
    });

    test('Defaults safely when optional nested map is null', () {
      final json = makeValidJson();
      json['Country'] = null;

      final dto = CitySuggestionDto.fromJson(json);

      expect(dto.locationKey, '312');
      expect(dto.name, 'New York');
      expect(dto.region, 'Manhattan');
      expect(dto.country, '');
    });
  });

  group('.toEntity()', () {
    test('Convert a valid structure to a real CitySuggestion object', () {
      final dto = makeValidDto();
      final suggestion = dto.toEntity();
      expect(suggestion, makeValidSuggestion());
    });
  });
}
