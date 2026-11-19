import 'package:flutter/foundation.dart';

class Endpoints {
  /// Root of the API. On a phone, run the app with
  /// `--dart-define=API_BASE_URL=http://<computer IP>:8000/api/v1/`
  /// and start the backend with `php artisan serve --host=0.0.0.0`.
  static String get baseUrl {
    const custom = String.fromEnvironment('API_BASE_URL');
    if (custom.isNotEmpty) return custom;
    // The Android emulator reaches the computer's 127.0.0.1 at 10.0.2.2.
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return 'http://${isAndroid ? '10.0.2.2' : '127.0.0.1'}:8000/api/v1/';
  }

  // Auth
  static const String registerStore = 'auth/register-store';
  static const String verify = 'auth/verify';
  static const String registrationCode = 'auth/registration-code';
  static const String login = 'auth/login';
  static const String logout = 'auth/logout';
  static const String refresh = 'auth/refresh';

  /// Calls made before signing in: they never carry the saved token.
  static const Set<String> public = {
    registerStore,
    verify,
    registrationCode,
    login,
    refresh,
  };
}
