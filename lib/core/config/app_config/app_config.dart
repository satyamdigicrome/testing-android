class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://backend-hywork.onrender.com/api',
  );

  static const String socketPath = String.fromEnvironment(
    'SOCKET_PATH',
    defaultValue: '/socket.io',
  );

  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  static const String googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );

  static const bool allowHttpApi = bool.fromEnvironment(
    'ALLOW_HTTP_API',
    defaultValue: false,
  );
}
