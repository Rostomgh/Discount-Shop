import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The card and redemption calls of the API, with the saved token. Every
/// status comes back as a response; MemberValidationRepository turns errors
/// into ApiExceptions.
class MemberValidationApi {
  /// [cardCode] is the 20 digits of the member's QR code: the card number
  /// then its 8-digit code, which changes every 30 seconds.
  /// 200: {"data": {"number": "...", "name": "...", "expires_at": "...",
  /// "state": "active", "has_paid_access": true, "checked_at": "..."}};
  /// 422 when the code is wrong or too old, or the membership has ended;
  /// 404 for an unknown card; 403 when the branch can't check cards.
  Future<Response<dynamic>> verifyCard({
    required int branchId,
    required String cardCode,
  }) => DioHelper.postData(
    url: Endpoints.verifyCard,
    data: {'branch_id': branchId, 'card_code': cardCode},
  );

  /// Applies an offer: [data] has idempotency_key, branch_id, card_code,
  /// offer_id, and purchase_minor or items, and coupon_code when needed.
  /// 201: {"data": {the redemption, with its "lines"}}; 422 with the reason
  /// it can't be applied (e.g. the member hasn't enough coins); 409 when
  /// "expected_coin_cost" isn't the discount's coin cost any more.
  Future<Response<dynamic>> redeem(Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.redemptions, data: data);
}
