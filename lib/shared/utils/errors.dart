import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Why an API call failed. Each kind has its own message for the partner
/// (see `errorMessage` in functions.dart).
enum ApiErrorType {
  /// No internet, or the server can't be reached.
  noConnection,
  timeout,

  /// 422: the server refused a field; see [ApiException.fieldErrors].
  validation,

  /// 429: too many attempts in a short time.
  tooManyAttempts,

  /// 401: the token is missing, expired or revoked.
  unauthorized,
  forbidden,
  notFound,

  /// 409: the data changed on the server (e.g. an offer edited elsewhere),
  /// or it already exists. The server's message says which.
  conflict,

  /// 503: a service the call needs isn't ready (e.g. the coin price of
  /// redemptions isn't set by the administrator yet).
  unavailable,

  /// 5xx.
  server,

  /// Not sent by the server: the account has no store yet, so store calls
  /// can't be made.
  noStore,

  /// Not sent by the server: the store has no branch the partner can work
  /// in, and scanning a card needs one.
  noBranch,
  unknown,
}

/// A failed API call. [message] and [fieldErrors] are the texts the server
/// sent, already in the app language (the API reads Accept-Language).
@immutable
class ApiException implements Exception {
  const ApiException(
    this.type, {
    this.message,
    this.fieldErrors = const {},
    this.statusCode,
  });

  /// Builds the error from a response whose status isn't 2xx.
  factory ApiException.fromResponse(Response<dynamic> response) {
    final status = response.statusCode ?? 0;
    final body = response.data;
    String? message;
    final fieldErrors = <String, String>{};

    // Laravel sends {"message": "...", "errors": {"email": ["..."], ...}}.
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map) {
        errors.forEach((field, messages) {
          final first = messages is List && messages.isNotEmpty
              ? messages.first
              : messages;
          if (first is String && first.trim().isNotEmpty) {
            fieldErrors['$field'] = first.trim();
          }
        });
      }
      final text = body['message'];
      if (text is String && text.trim().isNotEmpty) message = text.trim();
    }

    final type = switch (status) {
      422 => ApiErrorType.validation,
      429 => ApiErrorType.tooManyAttempts,
      401 => ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      409 => ApiErrorType.conflict,
      503 => ApiErrorType.unavailable,
      >= 500 => ApiErrorType.server,
      _ => ApiErrorType.unknown,
    };
    return ApiException(
      type,
      message: message,
      fieldErrors: fieldErrors,
      statusCode: status,
    );
  }

  /// Builds the error from a call that got no usable response.
  factory ApiException.fromDio(DioException error) {
    final response = error.response;
    if (response != null) return ApiException.fromResponse(response);
    return ApiException(switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => ApiErrorType.timeout,
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate => ApiErrorType.noConnection,
      _ => ApiErrorType.unknown,
    });
  }

  final ApiErrorType type;
  final String? message;

  /// The first error of each refused field, e.g. {'email': '...'}.
  final Map<String, String> fieldErrors;
  final int? statusCode;

  /// The most precise text from the server: the first field error, or else
  /// its message (which may end with "(and 2 more errors)").
  String? get serverMessage =>
      fieldErrors.isNotEmpty ? fieldErrors.values.first : message;

  @override
  String toString() =>
      'ApiException($type, status: $statusCode, ${serverMessage ?? ''})';
}

/// Sends [request] and returns the JSON body of its 2xx response.
/// Throws an [ApiException] for any other status, a network failure or a
/// body that isn't a JSON object.
Future<Map<String, dynamic>> sendRequest(
  Future<Response<dynamic>> Function() request,
) async {
  final Response<dynamic> response;
  try {
    response = await request();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }

  final status = response.statusCode ?? 0;
  if (status < 200 || status >= 300) throw ApiException.fromResponse(response);

  final body = response.data;
  if (body is Map<String, dynamic>) return body;
  // E.g. an HTML page from a proxy instead of the API's JSON.
  throw ApiException(ApiErrorType.unknown, statusCode: status);
}

/// Sends [request], which gets a file (DioHelper.download), and returns its
/// bytes. Throws an [ApiException] like [sendRequest]: the API's error
/// answers are still JSON, read from the bytes.
Future<Uint8List> sendDownload(
  Future<Response<dynamic>> Function() request,
) async {
  final Response<dynamic> response;
  try {
    response = await request();
  } on DioException catch (e) {
    throw ApiException.fromDio(e);
  }

  final status = response.statusCode ?? 0;
  final data = response.data;
  if (status < 200 || status >= 300) {
    Object? body;
    if (data is List<int>) {
      try {
        body = jsonDecode(utf8.decode(data));
      } on FormatException {
        // Not JSON (e.g. a proxy's page): only the status tells why.
      }
    }
    throw ApiException.fromResponse(
      Response(
        requestOptions: response.requestOptions,
        statusCode: status,
        data: body,
      ),
    );
  }
  if (data is Uint8List) return data;
  if (data is List<int>) return Uint8List.fromList(data);
  throw ApiException(ApiErrorType.unknown, statusCode: status);
}
