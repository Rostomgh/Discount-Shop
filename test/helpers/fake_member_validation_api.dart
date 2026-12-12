import 'package:discount_shop/features/member_validation/model/member_validation_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';
import 'fake_auth_api.dart';
import 'fake_history_api.dart';

/// A [MemberValidationApi] that answers from [answers] (see [FakeApi]).
/// Every card is Soundous Bel's, and every redemption succeeds.
class FakeMemberValidationApi with FakeApi implements MemberValidationApi {
  FakeMemberValidationApi() {
    answers
      ..['verifyCard'] = cardResponse()
      ..['redeem'] = dataResponse(redemptionJson(), status: 201);
  }

  @override
  Future<Response<dynamic>> verifyCard({
    required int branchId,
    required String cardCode,
  }) => answer('verifyCard', (branchId: branchId, cardCode: cardCode));

  @override
  Future<Response<dynamic>> redeem(Map<String, dynamic> data) =>
      answer('redeem', data);
}

/// The 20 digits of a member's QR code: card number, then its code of the
/// moment.
const cardCode = '09428133990112345678';

/// POST store/cards/verify for a member whose card is valid.
Response<dynamic> cardResponse({
  String name = 'Soundous Bel',
  String state = 'active',
}) => dataResponse({
  'number': '094281339901',
  'name': name,
  'expires_at': '2027-03-01T00:00:00.000000Z',
  'state': state,
  'has_paid_access': true,
  'checked_at': apiDate(DateTime.now()),
});

/// What the API answers for a card code that is too old.
Response<dynamic> expiredCodeResponse() =>
    apiResponse(422, {'message': 'Code de carte invalide ou expiré.'});
