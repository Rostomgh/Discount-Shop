import 'package:discount_shop/features/support/model/support_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';

/// A [SupportApi] that answers from [answers] (see [FakeApi]). Starts with
/// the messages of [defaultSupportRequests]; a message sent is answered as
/// the API saves it (id 10, open).
class FakeSupportApi with FakeApi implements SupportApi {
  FakeSupportApi() {
    answers['requests'] = pageResponse(defaultSupportRequests());
    answers['send'] = (Object? data) {
      final sent = data as Map<String, dynamic>;
      return dataResponse(
        supportRequestJson(
          id: 10,
          topic: sent['topic'] as String,
          message: sent['message'] as String,
        ),
        status: 201,
      );
    };
  }

  @override
  Future<Response<dynamic>> requests({required int page}) =>
      answer('requests', page);

  @override
  Future<Response<dynamic>> send(Map<String, dynamic> data) =>
      answer('send', data);
}

/// A message to the support team as the API answers it: open unless it
/// has a [reply].
Map<String, dynamic> supportRequestJson({
  int id = 1,
  String topic = 'Coupon refusé',
  String message = 'Un membre ne peut pas utiliser son coupon.',
  String? reply,
  DateTime? createdAt,
}) => {
  'id': id,
  'user_id': 7,
  'topic': topic,
  'message': message,
  'status': reply == null ? 'open' : 'resolved',
  'reply': reply,
  'resolved_at': reply == null ? null : apiDate(DateTime.now()),
  'created_at': apiDate(createdAt ?? DateTime(2026, 12, 9, 10)),
};

/// An answered message about a coupon, and an open one about the logo.
List<Map<String, dynamic>> defaultSupportRequests() => [
  supportRequestJson(
    id: 2,
    topic: 'Logo du magasin',
    message: 'Mon logo ne s’affiche pas dans l’application des membres.',
    createdAt: DateTime(2026, 12, 9, 15),
  ),
  supportRequestJson(
    reply: 'Le coupon était expiré ; nous en avons créé un nouveau.',
    createdAt: DateTime(2026, 12, 8, 9),
  ),
];
