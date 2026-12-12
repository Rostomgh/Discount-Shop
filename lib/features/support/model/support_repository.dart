import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import 'support_api.dart';
import 'support_request_model.dart';

/// The account's messages to the support team, from the API. Every method
/// throws an ApiException when the API refuses or can't be reached.
class SupportRepository {
  SupportRepository(this._api);

  final SupportApi _api;

  /// One page (20) of the messages, newest first.
  Future<Paginated<SupportRequestModel>> getRequests({int page = 1}) async {
    final body = await sendRequest(() => _api.requests(page: page));
    return Paginated.fromJson(body, SupportRequestModel.fromJson);
  }

  /// Sends [request]. Sending it again with the same [idempotencyKey]
  /// returns the message already sent instead of a second one.
  Future<SupportRequestModel> send(
    SupportRequestInputModel request, {
    required String idempotencyKey,
  }) async {
    final body = await sendRequest(
      () => _api.send({'idempotency_key': idempotencyKey, ...request.toJson()}),
    );
    return SupportRequestModel.fromJson(dataObject(body));
  }
}
