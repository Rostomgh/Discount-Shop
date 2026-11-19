import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../core/constant/constant.dart';
import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/errors.dart';
import '../../../shared/utils/persist_data.dart';
import 'auth_api.dart';
import 'register_model.dart';

/// Creating an account, confirming it, signing in and out. Every method
/// throws an [ApiException] when the API refuses or can't be reached.
class AuthRepository {
  AuthRepository(this._api);

  final AuthApi _api;

  /// Creates the account and returns the id of the code the API emailed
  /// (needed by [verifyEmail]). The account can't sign in before that.
  Future<String> register(RegisterModel data) async {
    final body = await sendRequest(() => _api.registerStore(data.toJson()));
    return _read(body, 'challenge_id');
  }

  /// Checks the emailed [code]. The partner is then signed in, and stays
  /// signed in after the app is closed.
  Future<void> verifyEmail({
    required String challengeId,
    required String code,
  }) async {
    final body = await sendRequest(
      () => _api.verify({
        'challenge_id': challengeId,
        'code': code,
        'device_name': AppConstants.deviceName,
      }),
    );
    await PersistData.saveSession(_read(body, 'token'), remember: true);
  }

  /// Emails a new code to [email] and returns its id; older codes stop
  /// working.
  Future<String> resendCode(String email) async {
    final body = await sendRequest(() => _api.registrationCode(email));
    return _read(body, 'challenge_id');
  }

  /// Signs in. When [remember] is false, the session ends at the next app
  /// start.
  Future<void> login({
    required String email,
    required String password,
    required bool remember,
  }) async {
    final body = await sendRequest(
      () => _api.login({
        'email': email,
        'password': password,
        'device_name': AppConstants.deviceName,
      }),
    );
    await PersistData.saveSession(_read(body, 'token'), remember: remember);
  }

  /// Forgets the session on this phone, then revokes its token on the
  /// server in the background. Never throws.
  Future<void> logout() async {
    String? token;
    try {
      token = await PersistData.getAccessToken();
      await PersistData.clearSession();
    } catch (e) {
      debugPrint('Clearing the session failed: $e');
    }
    if (token != null) unawaited(_revoke(token));
  }

  Future<void> _revoke(String token) async {
    try {
      await sendRequest(() => _api.logout(token));
    } catch (e) {
      // Offline: the token stays valid on the server until it expires.
      debugPrint('Revoking the token failed: $e');
    }
  }

  /// The non-empty text at [key] of a successful [body]. Anything else
  /// means the API changed, which the partner can't fix.
  static String _read(Map<String, dynamic> body, String key) {
    final value = body[key];
    if (value is String && value.isNotEmpty) return value;
    throw const ApiException(ApiErrorType.unknown);
  }

  // Separate client so the refresh call never goes through the auth
  // interceptor in DioHelper.
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      contentType: Headers.jsonContentType,
    ),
  );

  /// Exchanges [refreshToken] for a new access token, saves the new tokens
  /// and returns the new access token. Throws a [DioException] on failure.
  ///
  /// The API (Laravel Sanctum) has no refresh call yet: its tokens last 30
  /// days and no refresh token is ever saved, so DioHelper never calls this.
  static Future<String> refreshToken(String refreshToken) async {
    final response = await _dio.post(
      Endpoints.refresh,
      data: {'refreshToken': refreshToken},
    );

    // TODO: match these keys to your backend's refresh response.
    final data = response.data as Map<String, dynamic>;
    final accessToken = data['accessToken'] as String;
    final newRefreshToken = data['refreshToken'] as String? ?? refreshToken;
    final expiresIn = (data['expiresIn'] as num?)?.toInt() ?? 3600;

    await PersistData.persistTokens(
      accessToken: accessToken,
      refreshToken: newRefreshToken,
      expiryDate: DateTime.now().add(Duration(seconds: expiresIn)),
    );
    return accessToken;
  }
}
