class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://backend-hywork.onrender.com/api',
  );

  static const bool allowHttpApi = bool.fromEnvironment(
    'ALLOW_HTTP_API',
    defaultValue: false,
  );
}
