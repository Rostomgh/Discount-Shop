import 'package:dio/dio.dart';

import 'fake_auth_api.dart';

/// What the fake APIs share: each call is answered from [answers] and kept
/// in [calls].
mixin FakeApi {
  /// The answer of each call, by method name: a [Response], a
  /// [DioException] to throw, or a function that gets what the call sent
  /// and returns one of them.
  final Map<String, Object> answers = {};
  final List<({String method, Object? data})> calls = [];

  /// What the last call to [method] sent.
  Object? sent(String method) =>
      calls.lastWhere((call) => call.method == method).data;

  int count(String method) =>
      calls.where((call) => call.method == method).length;

  Future<Response<dynamic>> answer(String method, [Object? data]) async {
    calls.add((method: method, data: data));
    var result = answers[method];
    if (result is Object Function(Object?)) result = result(data);
    if (result is DioException) throw result;
    if (result is Response<dynamic>) return result;
    throw StateError('No answer set for $method');
  }
}

/// One page of a list, as the API answers it.
Response<dynamic> pageResponse(
  List<Map<String, dynamic>> items, {
  int page = 1,
  int totalPages = 1,
  int? total,
}) => apiResponse(200, {
  'data': items,
  'pagination': {
    'current_page': page,
    'per_page': 20,
    'total': total ?? items.length,
    'total_pages': totalPages,
  },
});

/// {"data": [json]} with [status], as a create or update answers.
Response<dynamic> dataResponse(Map<String, dynamic> json, {int status = 200}) =>
    apiResponse(status, {'data': json});

/// [time] as the API writes dates.
String apiDate(DateTime time) => time.toUtc().toIso8601String();
