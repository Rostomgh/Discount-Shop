import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The account calls of the API. Every status comes back as a response;
/// [AuthRepository] turns errors into ApiExceptions.
class AuthApi {
  /// Creates a store-app account. 201: {"challenge_id": "..."}; the API
  /// emails a 6-digit code to confirm it.
  Future<Response<dynamic>> registerStore(Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.registerStore, data: data);

  /// Checks the emailed code. 200: {"token": "...", "token_type": "Bearer"}.
  Future<Response<dynamic>> verify(Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.verify, data: data);

  /// Emails a new code. 200: {"challenge_id": "...", "message": "..."}.
  Future<Response<dynamic>> registrationCode(String email) =>
      DioHelper.postData(
        url: Endpoints.registrationCode,
        data: {'email': email},
      );

  /// 200: {"token": "...", "token_type": "Bearer"}.
  Future<Response<dynamic>> login(Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.login, data: data);

  /// Revokes [token] on the server.
  Future<Response<dynamic>> logout(String token) =>
      DioHelper.postData(url: Endpoints.logout, data: const {}, token: token);
}
