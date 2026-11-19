import 'package:discount_shop/features/auth/model/auth_api.dart';
import 'package:discount_shop/features/auth/model/auth_repository.dart';
import 'package:discount_shop/shared/utils/dep_inj.dart';
import 'package:dio/dio.dart';

/// An [AuthApi] that answers from [answers] instead of calling the server,
/// and keeps what each call sent.
class FakeAuthApi implements AuthApi {
  /// The answer of each call, by method name: a [Response], or a
  /// [DioException] to throw.
  final Map<String, Object> answers = {};
  final List<({String method, Object? data})> calls = [];

  /// What the last call to [method] sent.
  Object? sent(String method) =>
      calls.lastWhere((call) => call.method == method).data;

  Future<Response<dynamic>> _answer(String method, Object? data) async {
    calls.add((method: method, data: data));
    final answer = answers[method];
    if (answer is DioException) throw answer;
    if (answer is Response<dynamic>) return answer;
    throw StateError('No answer set for $method');
  }

  @override
  Future<Response<dynamic>> registerStore(Map<String, dynamic> data) =>
      _answer('registerStore', data);

  @override
  Future<Response<dynamic>> verify(Map<String, dynamic> data) =>
      _answer('verify', data);

  @override
  Future<Response<dynamic>> registrationCode(String email) =>
      _answer('registrationCode', email);

  @override
  Future<Response<dynamic>> login(Map<String, dynamic> data) =>
      _answer('login', data);

  @override
  Future<Response<dynamic>> logout(String token) => _answer('logout', token);
}

/// A response with [status] and a JSON [body], as DioHelper returns it.
Response<dynamic> apiResponse(int status, [Object? body]) =>
    Response(requestOptions: RequestOptions(), statusCode: status, data: body);

/// A Laravel validation error (422) for each field of [errors].
Response<dynamic> validationError(Map<String, String> errors) =>
    apiResponse(422, {
      'message': errors.values.first,
      'errors': {
        for (final error in errors.entries) error.key: [error.value],
      },
    });

/// A call that never reached the server.
DioException noConnection() => DioException.connectionError(
  requestOptions: RequestOptions(),
  reason: 'Connection refused',
);

/// Makes the app's routes use a repository on top of a new [FakeAuthApi],
/// and returns that API.
FakeAuthApi useFakeAuthApi() {
  final api = FakeAuthApi();
  if (DepInj.locator.isRegistered<AuthRepository>()) {
    DepInj.locator.unregister<AuthRepository>();
  }
  DepInj.locator.registerSingleton<AuthRepository>(AuthRepository(api));
  return api;
}
