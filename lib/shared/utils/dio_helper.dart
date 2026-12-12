import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/constant/endpointes.dart';
import '../../features/auth/model/auth_repository.dart';
import 'persist_data.dart';
export 'package:dio/dio.dart';

/// [DioHelper] is a class that contains all the methods that are used to
/// communicate with the API
///
/// [dio] is the instance of the Dio package
///
/// [init] is used to initialize the Dio package
///
/// [getData] is used to get data from the API
///
/// [postData] is used to post data to the API
///
/// [putData] is used to put data to the API
///
/// [deleteData] is used to delete data from the API
///
///
class DioHelper {
  static late Dio dio;

  /// The app language, sent as Accept-Language so the API answers in it,
  /// error messages included. Kept up to date by LangCubit.
  static String language = 'en';

  /// This method is used to initialize the Dio package
  /// [init] is used to initialize the Dio package
  /// [dio] is the instance of the Dio package
  /// [baseUrl] is the base url of the API
  /// [connectTimeout] is the time to wait for the server to send data
  /// [receiveTimeout] is the time to wait for the server to send data
  /// [receiveDataWhenStatusError] is used to receive data when the status is an error
  /// [validateStatus] is used to validate the status
  /// [contentType] is the type of the content
  /// [responseType] is the type of the response
  ///

  static void init() {
    dio = Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15), // Quick fail if offline
        receiveTimeout: const Duration(minutes: 2), // Give slow APIs more time
        receiveDataWhenStatusError: true,
        // Every status comes back as a response; sendRequest (errors.dart)
        // turns the non-2xx ones into an ApiException.
        validateStatus: (_) => true,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        headers: {'Accept': 'application/json'},
      ),
    );

    bool isRefreshing = false;
    Completer<void>? refreshCompleter;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers['Accept-Language'] = language;

          // Register, verify and login happen before there is a session, and
          // a call given its own token (log out) must keep it.
          if (Endpoints.public.any(options.path.endsWith) ||
              options.headers.containsKey('Authorization')) {
            return handler.next(options);
          }

          final expiryDate = await PersistData.getTokenExpiry();
          final refreshToken = await PersistData.getRefreshToken();
          var accessToken = await PersistData.getAccessToken();

          final isTokenExpired =
              expiryDate != null &&
              DateTime.now()
                  .add(const Duration(seconds: 5))
                  .isAfter(expiryDate);

          if (isTokenExpired && refreshToken != null) {
            if (isRefreshing) {
              debugPrint("⏳ Waiting for ongoing refresh to complete...");
              await refreshCompleter?.future;
              // Pick up the token saved by the refresh we waited for.
              accessToken = await PersistData.getAccessToken();
            } else {
              isRefreshing = true;
              refreshCompleter = Completer();

              try {
                accessToken = await AuthRepository.refreshToken(refreshToken);
              } catch (err) {
                debugPrint("❌ Refresh token error (onRequest): $err");
                await PersistData.clearAuthData();
                return handler.reject(
                  DioException(
                    requestOptions: options,
                    error: "Session expired - please login again",
                  ),
                );
              } finally {
                isRefreshing = false;
                refreshCompleter?.complete();
                refreshCompleter = null;
              }
            }
          }

          if (accessToken != null) {
            options.headers['Authorization'] = 'Bearer $accessToken';
          } else {
            debugPrint("⚠️ No access token available to attach to request");
          }

          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401 &&
              !(error.requestOptions.extra['retried'] == true)) {
            final refreshToken = await PersistData.getRefreshToken();

            if (refreshToken != null) {
              try {
                final newAccess = await AuthRepository.refreshToken(
                  refreshToken,
                );

                final retryOptions = error.requestOptions
                  ..extra['retried'] = true;
                retryOptions.headers['Authorization'] = 'Bearer $newAccess';

                debugPrint("🔁 Retrying original request...");
                final cloneReq = await dio.fetch(retryOptions);
                return handler.resolve(cloneReq);
              } catch (err) {
                debugPrint("❌ Refresh after 401 failed: $err");
                await PersistData.clearAuthData();
              }
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// [getData] is used to get data from the API
  /// [url] is the endpoint of the API
  /// [query] is the query of the API
  /// [token] is the token of the API
  ///
  /// example:
  /// ```dart
  /// return await DioHelper.getData(
  ///    url: "${Endpoints.member}/$id",
  ///    token: token,
  /// );
  ///
  /// ```
  ///

  static Future<Response> getData({
    required String url,
    Map<String, dynamic>? query,
    String? token,
  }) async {
    return await dio.get(url, queryParameters: query, options: _options(token));
  }

  /// Gets a file (e.g. a CSV export): its bytes come back as they are, as a
  /// list of ints, and so do the JSON error answers (see sendDownload in
  /// errors.dart).
  static Future<Response> download({
    required String url,
    Map<String, dynamic>? query,
  }) async {
    return await dio.get(
      url,
      queryParameters: query,
      options: Options(responseType: ResponseType.bytes),
    );
  }

  /// Without a [token], the interceptor adds the saved one (if any).
  static Options _options(String? token) =>
      Options(headers: {if (token != null) 'Authorization': 'Bearer $token'});

  /// [postData] is used to post data to the API
  /// [url] is the endpoint of the API
  /// [query] is the query of the API
  /// [data] is the data of the API
  /// [token] is the token of the API
  ///
  /// example:
  /// ```dart
  /// return await DioHelper.postData(
  ///  url: Endpoints.login,
  ///  data: {
  ///  'email': email,
  ///  'password': password,
  ///  },
  /// );
  ///
  /// ```

  static Future<Response> postData({
    required String url,
    Map<String, dynamic>? query,
    required Map<String, dynamic> data,
    String? token,
  }) async {
    return await dio.post(
      url,
      queryParameters: query,
      data: data,
      options: _options(token),
    );
  }

  /// Sends [data] as multipart/form-data, e.g. a picture:
  /// `FormData.fromMap({'image': await MultipartFile.fromFile(path)})`.
  static Future<Response> postFormData({
    required String url,
    required FormData data,
    String? token,
  }) async {
    return await dio.post(url, data: data, options: _options(token));
  }

  /// [putData] is used to put data to the API
  /// [url] is the endpoint of the API
  /// [query] is the query of the API
  /// [data] is the data of the API
  /// [token] is the token of the API
  ///
  /// example:
  /// ```dart
  /// return await DioHelper.putData(
  /// url: "${Endpoints.member}/$id",
  /// token: token,
  /// data: {
  /// 'memberName': memberName,
  /// },
  /// );
  /// ```
  ///
  ///

  static Future<Response> putData({
    required String url,
    Map<String, dynamic>? query,
    Map<String, dynamic>? data,
    String? token,
  }) async {
    return await dio.put(
      url,
      queryParameters: query,
      data: data,
      options: _options(token),
    );
  }

  /// [deleteData] is used to delete data from the API
  /// [url] is the endpoint of the API
  /// [query] is the query of the API
  /// [data] is the data of the API
  /// [token] is the token of the API
  ///
  /// example:
  /// ```dart
  /// return await DioHelper.deleteData(
  /// url: "${Endpoints.member}/$id",
  /// token: token,
  /// );
  /// ```
  ///

  static Future<Response> deleteData({
    required String url,
    Map<String, dynamic>? query,
    Map<String, dynamic>? data,
    String? token,
  }) async {
    return await dio.delete(
      url,
      queryParameters: query,
      data: data,
      options: _options(token),
    );
  }

  static Future<Response> patchData({
    required String url,
    Map<String, dynamic>? query,
    Map<String, dynamic>? data,
    String? token,
  }) async {
    return await dio.patch(
      url,
      queryParameters: query,
      data: data,
      options: _options(token),
    );
  }
}
