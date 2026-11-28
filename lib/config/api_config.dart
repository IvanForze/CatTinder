class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'CAT_API_BASE_URL',
    defaultValue: 'https://api.thecatapi.com/v1',
  );

  static const String apiKey = String.fromEnvironment(
    'CAT_API_KEY',
    defaultValue: '',
  );
}
