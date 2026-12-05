abstract final class ApiConfig {
  static final String apiKey = String.fromEnvironment("ACCUWEATHER_API_KEY");
  static const String apiURL = "https://dataservice.accuweather.com";
  static const Duration timeoutDuration = Duration(seconds: 15);

  static bool hasApiKey() {
    return apiKey.trim().isNotEmpty;
  }
}
