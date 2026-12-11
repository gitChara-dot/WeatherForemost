# WeatherForemost

A Flutter mobile weather application backed by the AccuWeather API. Users search cities with debounced autocomplete, attach a custom description, and track current weather conditions in a dynamic list with light and dark theme support.

## Architecture

The project follows Clean Architecture organized by feature (`features/weather/`) with shared infrastructure under `lib/core/`:

- `lib/core/config/`: Compile-time environment configuration (`ApiConfig`) reading `ACCUWEATHER_API_KEY` via `--dart-define`.
- `lib/core/error/`: Data-layer `sealed class DataException`, domain-layer `sealed class Failure`, exhaustive `mapDataExceptionToFailure`, and generic `sealed class Result<T>` (`Success` / `Error`).
- `lib/core/network/`: Centralized `DioClient` factory with explicit connect, receive, and send timeouts, `ApiInterceptor` injecting `Authorization: Bearer <key>`, and `dio_exception_mapper.dart` mapping network errors, timeouts, and HTTP `400`, `401`, `403`, `404`, `429`, and `500+` responses.
- `lib/core/theme/`: Material 3 light and dark `ThemeData` (`AppTheme`) and `ThemeCubit`.
- `lib/core/utils/`: Defensive nested JSON traversal extension (`JsonParsing`) and weather icon/time formatting helpers (`date_and_icon_formatter.dart`).
- `lib/features/weather/domain/`: Pure Dart entities (`CitySuggestion`, `CurrentWeather`, `TrackedCity`) and the abstract `WeatherRepository` contract. Zero Flutter or `Dio` imports.
- `lib/features/weather/data/`: Defensive DTOs (`CitySuggestionDto`, `CurrentWeatherDto`), `WeatherRemoteDataSource` (`Dio` calls and payload shape validation), and `WeatherRepositoryImpl` (DTO-to-entity mapping and `DataException`-to-`Failure` translation).
- `lib/features/weather/presentation/`: `flutter_bloc` Cubits (`WeatherCubit`, `CitySearchCubit`), Material 3 pages (`MainShellPage`, `CitiesPage`, `HomeOverviewPage`, `ProfilePage`), and reusable widgets (`WeatherCityCard`, `AddCityBottomSheet`, `NoDataFoundWidget`).

Dependency rule: `presentation` and `data` both depend inward on `domain` and never import each other. `lib/main.dart` acts as the composition root wiring concrete implementations into `RepositoryProvider` and `MultiBlocProvider`.

## Key Engineering Decisions

- **Defensive Null-Safe JSON Parsing:** External API responses are treated as untrusted `Object?` data at the boundary. `JsonParsing.getValue<T>` traverses nested maps safely without force-unwrapping (`!`), handles `int`-to-`double` numeric coercion, validates required identity fields, and falls back gracefully on optional null or malformed fields.
- **Explicit Error Handling (`Result<T>`):** Because Dart does not have checked exceptions, `WeatherRepository` returns a `sealed class Result<T>` (`Success` / `Error`) carrying a `sealed class Failure`. Exhaustive `switch` checks guarantee error states are handled explicitly while preserving already-tracked cities in `WeatherState`.
- **Rate-Limit Protection:** City autocomplete input is debounced with a cancellable `Timer` and ignores queries shorter than two characters to avoid redundant requests against AccuWeather's daily quota.
- **Secret Management:** API keys are never hardcoded or committed. Local environment files (`env.json`, `.env`) are listed in `.gitignore`, and `env.example.json` documents the required key name.
- **AI Context Harness:** Project architecture rules, SOLID/SRP principles, security guidelines, and error mappings are documented in `CLAUDE.md`.

## Getting Started

### Prerequisites

- Flutter SDK (Dart SDK `^3.13.4` or compatible Flutter 3.x toolchain)
- An AccuWeather Developer API key from https://developer.accuweather.com/

### Configuration

1. Install dependencies:

```bash
flutter pub get
```

2. Copy `env.example.json` to `env.json` (which is gitignored) and insert your AccuWeather API key:

```json
{
  "ACCUWEATHER_API_KEY": "your_accuweather_api_key"
}
```

### Running the Application

Run with `env.json`:

```bash
flutter run --dart-define-from-file=env.json
```

To target a specific connected device (list devices with `flutter devices`):

```bash
flutter run -d <device_id> --dart-define-from-file=env.json
```

Alternatively, pass the key inline without creating `env.json`:

```bash
flutter run --dart-define=ACCUWEATHER_API_KEY=your_accuweather_api_key
```

## Verification and Testing

Run static analysis (Effective Dart compliance):

```bash
flutter analyze
```

Run the full automated test suite (no live network calls; all network dependencies are mocked):

```bash
flutter test
```

### Test Coverage

- **Data Layer Unit Tests (`test/features/weather/data/`):** Defensive JSON parsing for `CitySuggestionDto` and `CurrentWeatherDto` (valid payloads, missing fields, wrong runtime types, numeric coercion, malformed dates, empty payloads, `.toEntity()`) and `WeatherRepositoryImpl` success and error mapping across all `DataException` subtypes using `mocktail`.
- **State Management Tests (`test/core/theme/`, `test/features/weather/presentation/cubit/`):** State transition and debounce verification for `ThemeCubit`, `CitySearchCubit`, and `WeatherCubit` using `bloc_test`.
- **Widget Tests (`test/features/weather/presentation/`):** Rendering and interaction checks for weather cards, bottom sheet validation and autocomplete selection, and main list empty/loading/loaded/error states using `flutter_test`.
