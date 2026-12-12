import '../../../shared/utils/errors.dart';
import '../../../shared/utils/paginated.dart';
import '../../profile/model/profile_repository.dart';
import 'discount_model.dart';
import 'discounts_api.dart';

/// The store's discounts ("offers" for the API) and their coupon codes.
/// The store comes from [ProfileRepository]. Every method throws an
/// ApiException when the API refuses or can't be reached.
class DiscountsRepository {
  DiscountsRepository(this._api, this._store);

  final DiscountsApi _api;
  final ProfileRepository _store;

  /// Every discount of the store (staff only see the ones of their
  /// branches), newest first.
  Future<List<DiscountModel>> getDiscounts() async {
    final shop = await _store.shopId();
    return Paginated.all(
      (page) async => Paginated.fromJson(
        await sendRequest(() => _api.offers(shop, page)),
        DiscountModel.fromJson,
      ),
    );
  }

  /// Creates a discount; it waits for an administrator's approval.
  Future<DiscountModel> create(DiscountInputModel input) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.createOffer(shop, input.toJson()),
    );
    return DiscountModel.fromJson(dataObject(body));
  }

  /// Replaces [discount]'s definition with [input]. An approved discount
  /// stays approved; a rejected one goes back to review. Throws a conflict
  /// when it was changed elsewhere since it was loaded.
  Future<DiscountModel> update(
    DiscountModel discount,
    DiscountInputModel input,
  ) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.updateOffer(shop, discount.id, {
        ...input.toJson(),
        'version': discount.version,
      }),
    );
    return DiscountModel.fromJson(dataObject(body));
  }

  /// Pauses [discount], or reactivates it (it must be approved, and not
  /// over).
  Future<DiscountModel> setPaused(
    DiscountModel discount, {
    required bool paused,
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.setOfferPaused(
        shop,
        discount.id,
        version: discount.version,
        paused: paused,
      ),
    );
    return DiscountModel.fromJson(dataObject(body));
  }

  /// One page (20 codes) of the coupon codes of the discount [discountId],
  /// newest first.
  Future<Paginated<CouponModel>> getCoupons(
    int discountId, {
    int page = 1,
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(() => _api.coupons(shop, discountId, page));
    return Paginated.fromJson(body, CouponModel.fromJson);
  }

  /// Makes [quantity] random codes, or the one [code] the partner chose,
  /// each usable [maxUses] times. Sending the same [idempotencyKey] again
  /// (after a lost answer) returns the same codes instead of new ones.
  Future<List<CouponModel>> createCoupons(
    int discountId, {
    required String idempotencyKey,
    required int quantity,
    required int maxUses,
    String? code,
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.createCoupons(
        shop,
        discountId,
        idempotencyKey: idempotencyKey,
        quantity: quantity,
        maxUses: maxUses,
        code: code,
      ),
    );
    final coupons = dataObject(body)['coupons'];
    if (coupons is! List) return const [];
    return coupons
        .whereType<Map<String, dynamic>>()
        .map(CouponModel.fromJson)
        .toList();
  }

  /// Turns [coupon] on or off; used codes keep their history.
  Future<CouponModel> setCouponActive(
    int discountId,
    CouponModel coupon, {
    required bool active,
  }) async {
    final shop = await _store.shopId();
    final body = await sendRequest(
      () => _api.setCouponActive(
        shop,
        discountId,
        coupon.id,
        version: coupon.version,
        active: active,
      ),
    );
    return CouponModel.fromJson(dataObject(body));
  }
}
