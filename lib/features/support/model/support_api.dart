import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The support calls of the API (the account's own messages, with or
/// without a store), with the saved token. Every status comes back as a
/// response; SupportRepository turns errors into ApiExceptions.
class SupportApi {
  /// The account's messages, newest first, 20 per page. 200: {"data":
  /// [{"id": 4, "user_id": 7, "topic": "...", "message": "...", "status":
  /// "open" or "resolved", "reply": "..." or null, "resolved_at": ...,
  /// "created_at": "..."}], "pagination": {...}}.
  Future<Response<dynamic>> requests({required int page}) =>
      DioHelper.getData(url: Endpoints.supportRequests, query: {'page': page});

  /// Sends {"idempotency_key": "uuid", "topic": "..." (150 characters at
  /// most), "message": "..." (5000 at most)}. 201: {"data": {...as in
  /// [requests]}}; 200 with the same message when the same key and content
  /// were already sent; 409 when the key was used for another message; 429
  /// after 5 a minute.
  Future<Response<dynamic>> send(Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.supportRequests, data: data);
}
