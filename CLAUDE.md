#Project Guidelines and Architecture Harness

This file defines the architecture, engineering principles, security rules, and coding standards for the WeatherForemost Flutter application. Follow these guidelines in every change, refactor, and review.

## Project Overview

WeatherForemost is a mobile weather tracking application built with Flutter and the AccuWeather API. Users search for cities using autocomplete, attach a custom description, and track current weather conditions in a dynamic list with support for light and dark themes.

## Architecture and Dependency Rules

The project follows Clean Architecture organized by feature, with shared infrastructure in core.

Folder layout:
- lib/core/config: Environment configuration and constants (API base URL, compile-time API key lookup).
- lib/core/error: Typed data-layer exceptions and domain-layer sealed Failure classes.
- lib/core/network: Dio client configuration, interceptors, and error mapping.
- lib/core/theme: Material 3 light and dark theme definitions and ThemeCubit.
- lib/core/utils: Pure helper functions such as weather icon mapping and time formatting.
- lib/features/weather/domain/entities: Pure Dart domain models (CitySuggestion, TrackedCity).
- lib/features/weather/domain/repositories: Abstract repository contracts.
- lib/features/weather/data/models: AccuWeather DTOs with defensive JSON parsing and entity mappers.
- lib/features/weather/data/datasources: Remote API client interfaces and Dio implementations.
- lib/features/weather/data/repositories: Concrete repository implementations that coordinate data sources and map exceptions to Failures.
- lib/features/weather/presentation/cubit: State management using flutter_bloc Cubits and sealed states.
- lib/features/weather/presentation/pages: Top-level screens and navigation shell.
- lib/features/weather/presentation/widgets: Small, reusable UI components.
- test/fixtures: Local JSON fixtures representing normal, empty, and malformed API responses.

Strict dependency direction:
- Presentation depends on Domain only. Widgets and Cubits must never import Dio, DTOs, or DataSources.
- Data depends on Domain and Core. DTOs convert raw payloads into Domain entities before leaving the Data layer.
- Domain depends on pure Dart only. Domain files must never import Flutter widgets, Material packages, or HTTP libraries.

## Follow before you contribute:

Single Responsibility Principle (SRP):
- Every class, widget, and function must have one clear reason to change.
- Keep UI layout, state management, HTTP networking, JSON parsing, and formatting in separate classes.
- Widgets only render state and forward user intents to a Cubit. Never run HTTP calls, JSON parsing, or business validation directly inside a Widget.
- DTOs handle raw JSON serialization and mapping only. Domain entities represent clean app concepts only.
- Break complex screens into focused, named private or shared widgets instead of deeply nested build methods.
- Keep helper methods short and focused on a single transformation or validation step.

Open/Closed Principle (OCP):
- Extend behavior by adding new classes or sealed subtypes (for example, new Failure or State variants) rather than rewriting conditional chains across unrelated files.
- Use Dart 3 sealed classes with exhaustive switch expressions so adding a new state or failure is checked at compile time.

Liskov Substitution Principle (LSP):
- Any implementation or test mock of a Repository or DataSource must honor the same contract, return types, and error semantics as the real implementation.

Interface Segregation Principle (ISP):
- Keep abstract contracts small and cohesive. Do not force a class or widget to depend on methods or data fields it does not use.

Dependency Inversion Principle (DIP):
- High-level layers (Cubits and UI) depend on abstract Repository contracts in the Domain layer, not on concrete Dio or DataSource classes.
- Inject dependencies through constructors so every layer can be tested in isolation with mocks.

## Security and Safety Guidelines

- Never hardcode API keys, tokens, passwords, or private endpoints anywhere in source code, comments, or tests.
- Never commit .env files or local secret configuration files to Git. Keep .env and secret files listed in .gitignore.
- Provide API keys at build or run time using --dart-define (or a gitignored environment file paired with a committed .env.example that contains placeholder names only).
- Never print, log, or display API keys in console output, Dio interceptors, error banners, or crash reports. Redact Authorization headers (Bearer tokens) and any sensitive query parameters before logging request details or errors.
- Never disable SSL or TLS certificate validation.
- Never display raw stack traces, server payloads, or internal exception strings directly to users. Map errors to clear, user-friendly messages.
- Treat all external API data as untrusted input and validate it at the Data layer boundary before constructing Domain entities.

## Networking and Error Handling

- Use Dio as the single HTTP client, configured centrally in lib/core/network.
- Configure explicit connect, receive, and send timeouts on every Dio instance.
- Inject the AccuWeather API key through a dedicated Dio interceptor rather than duplicating it across endpoint calls.
- Handle and distinguish network connectivity failures, timeouts, invalid or missing API keys, and HTTP status codes using the error definitions in lib/core/error/exceptions.dart and lib/core/error/failures.dart as the single source of truth:
  - No connectivity / socket error: NetworkException -> NetworkFailure
  - Connect, send, or receive timeout: RequestTimeoutException -> RequestTimeoutFailure
  - HTTP 400 (bad request): BadRequestException -> BadRequestFailure
  - HTTP 401 (missing or invalid API key) and HTTP 403 (forbidden): UnauthorizedException -> UnauthorizedFailure
  - HTTP 404 (not found): NotFoundException -> NotFoundFailure
  - HTTP 429 (AccuWeather quota exceeded): RateLimitException -> RateLimitFailure
  - HTTP 500+ (server error): ServerException -> ServerFailure
  - Malformed or unexpected JSON structure: ParsingException -> ParsingFailure
  - Unclassified errors: UnexpectedFailure
- Catch low-level DioException and parsing errors in the Data layer and convert them into typed domain Failures via Result<T> so the UI can show clear feedback and a retry action.
- Debounce city autocomplete input and enforce a minimum query length before making network calls to protect user experience and API rate limits.

## Defensive Null Safety and JSON Parsing

- Never use the bang operator (!) on untrusted JSON values or nullable API fields.
- Check runtime types safely when reading from Map<String, dynamic> or List<dynamic> payloads.
- Always provide safe null-aware access (?.) and sensible fallback defaults (??) for optional or missing fields.
- Guard against empty arrays, unexpected null nested objects, and malformed date strings so partial API payloads never crash the application.

## State Management and UI Standards

- Use flutter_bloc (Cubit) for state management, Equatable for value equality, and Dart 3 sealed classes for finite UI states.
- Use ListView.builder for all dynamic lists, including tracked city cards and city autocomplete suggestions.
- Follow Material 3 theming through Theme.of(context) and ColorScheme so both light and dark modes work consistently without hardcoded colors scattered across widgets.
- Use const constructors wherever possible to minimize unnecessary widget rebuilds.
- Build responsive layouts that handle varying mobile screen sizes, keyboard overlays, and text scaling without overflow errors.
- Always handle loading, empty, success, and error states explicitly in the UI.

## Automated Testing Standards

- Write unit tests for DTO parsing (including normal payloads, missing fields, null values, and wrong types), Repository error mapping, and Cubit state transitions using flutter_test, mocktail, and bloc_test.
- Write widget tests verifying empty state, populated list rendering, bottom sheet validation, error display, and user interactions.
- Never make live network requests to AccuWeather during automated tests. Use local JSON fixtures in test/fixtures and mocked dependencies.

## Code Quality and Git Workflow

- Follow Effective Dart style, naming, and documentation conventions strictly.
- Maintain zero warnings and zero errors from flutter analyze before every commit.
- Write clear, small commits using Conventional Commits (feat, fix, chore, refactor, test, docs).
- Keep all code, comments, documentation, and commit messages in English.
