class AppConfig {
  /// Set with `--dart-define-from-file=api_config/api.json` (or
  /// `--dart-define=API_BASE_URL=...`). Falls back to the live backend so a
  /// build made without the flag still reaches the server.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://backend-hywork.onrender.com/api',
  );

  /// Client/demo APKs against the HTTP staging API set this via
  /// `--dart-define=ALLOW_HTTP_API=true`. Production builds must stay HTTPS.
  static const bool allowHttpApi = bool.fromEnvironment(
    'ALLOW_HTTP_API',
    defaultValue: false,
  );
}
