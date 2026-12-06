abstract final class ApiConfig {
  static const String apiKey = String.fromEnvironment("ACCUWEATHER_API_KEY");
  static const String apiURL = "https://dataservice.accuweather.com";
  static const Duration timeoutDuration = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);

  static bool hasApiKey() {
    return apiKey.trim().isNotEmpty;
  }
}
