import 'package:google_sign_in/google_sign_in.dart';

import 'package:hywork/core/config/app_config/app_config.dart';

class GoogleSignInUnavailable implements Exception {
  const GoogleSignInUnavailable();
}

class GoogleIdTokenService {
  GoogleIdTokenService({GoogleSignIn? signIn})
    : _signIn = signIn ?? GoogleSignIn.instance;

  final GoogleSignIn _signIn;
  Future<void>? _initialization;

  static String? _value(String raw) {
    final value = raw.trim();
    return value.isEmpty ? null : value;
  }

  bool get isConfigured => _value(AppConfig.googleServerClientId) != null;

  Future<void> _initialize() {
    return _initialization ??= _signIn
        .initialize(
          clientId: _value(AppConfig.googleClientId),
          serverClientId: _value(AppConfig.googleServerClientId),
        )
        .catchError((Object error) {
          _initialization = null;
          throw error;
        });
  }

  Future<String?> requestIdToken() async {
    if (!isConfigured) throw const GoogleSignInUnavailable();
    await _initialize();
    if (!_signIn.supportsAuthenticate()) {
      throw const GoogleSignInUnavailable();
    }

    try {
      final account = await _signIn.authenticate(scopeHint: const ['email']);
      final token = account.authentication.idToken?.trim();
      if (token == null || token.isEmpty) {
        throw const FormatException('Google did not return an ID token.');
      }
      return token;
    } on GoogleSignInException catch (error) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return null;
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
        case GoogleSignInExceptionCode.uiUnavailable:
          throw const GoogleSignInUnavailable();
        default:
          rethrow;
      }
    }
  }

  Future<void> signOut() async {
    if (_initialization == null) return;
    try {
      await _initialization;
      await _signIn.signOut();
    } catch (_) {}
  }
}
