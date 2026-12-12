import '../../../core/constant/endpointes.dart';
import '../../../shared/utils/dio_helper.dart';

/// The offer and coupon calls of the API, with the saved token. Every
/// status comes back as a response; DiscountsRepository turns errors into
/// ApiExceptions.
class DiscountsApi {
  /// 200: {"data": [{"id": 1, "title": "...", "type": "percentage",
  /// "value": 1500, "status": "pending", "paused_at": null, "version": 1,
  /// "branch_ids": [1], ...}], "pagination": {...}}, 20 per page, newest
  /// first.
  Future<Response<dynamic>> offers(int shop, int page) =>
      DioHelper.getData(url: Endpoints.offers(shop), query: {'page': page});

  /// 201: {"data": {the offer}}; it waits for review ("pending").
  Future<Response<dynamic>> createOffer(int shop, Map<String, dynamic> data) =>
      DioHelper.postData(url: Endpoints.offers(shop), data: data);

  /// Replaces the whole offer; [data] also has its "version".
  /// 200: {"data": {...}}; 409 when it changed elsewhere.
  Future<Response<dynamic>> updateOffer(
    int shop,
    int offer,
    Map<String, dynamic> data,
  ) => DioHelper.putData(url: Endpoints.offer(shop, offer), data: data);

  /// Pauses or reactivates it (only approved offers come back).
  /// 200: {"data": {...}}.
  Future<Response<dynamic>> setOfferPaused(
    int shop,
    int offer, {
    required int version,
    required bool paused,
  }) => DioHelper.patchData(
    url: Endpoints.offerState(shop, offer),
    data: {'version': version, 'paused': paused},
  );

  /// 200: {"data": [{"id": 1, "code": "CP-...", "max_uses": 1,
  /// "used_count": 0, "remaining_uses": 1, "active": true, "version": 1}],
  /// "pagination": {...}}, newest first.
  Future<Response<dynamic>> coupons(int shop, int offer, int page) =>
      DioHelper.getData(
        url: Endpoints.coupons(shop, offer),
        query: {'page': page},
      );

  /// Makes [quantity] codes (1 to 500), or the one [code] the partner
  /// chose. Retrying with the same [idempotencyKey] doesn't make more.
  /// 201: {"data": {"id": "...", "quantity": 1, "coupons": [...]}}.
  Future<Response<dynamic>> createCoupons(
    int shop,
    int offer, {
    required String idempotencyKey,
    required int quantity,
    required int maxUses,
    String? code,
  }) => DioHelper.postData(
    url: Endpoints.couponBatches(shop, offer),
    data: {
      'idempotency_key': idempotencyKey,
      'quantity': quantity,
      'max_uses': maxUses,
      'code': ?code,
    },
  );

  /// Turns a code on or off. 200: {"data": {the coupon}}.
  Future<Response<dynamic>> setCouponActive(
    int shop,
    int offer,
    int coupon, {
    required int version,
    required bool active,
  }) => DioHelper.patchData(
    url: Endpoints.couponState(shop, offer, coupon),
    data: {'version': version, 'active': active},
  );
}
