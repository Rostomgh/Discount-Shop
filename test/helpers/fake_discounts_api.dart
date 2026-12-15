import 'package:discount_shop/features/discounts/model/discounts_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';

/// A [DiscountsApi] that answers from [answers] (see [FakeApi]). Starts with
/// the offers of [defaultOffers] and no coupon codes.
class FakeDiscountsApi with FakeApi implements DiscountsApi {
  FakeDiscountsApi() {
    answers
      ..['offers'] = offersResponse()
      ..['coupons'] = pageResponse(const []);
  }

  @override
  Future<Response<dynamic>> offers(int shop, int page) =>
      answer('offers', page);

  @override
  Future<Response<dynamic>> createOffer(int shop, Map<String, dynamic> data) =>
      answer('createOffer', data);

  @override
  Future<Response<dynamic>> updateOffer(
    int shop,
    int offer,
    Map<String, dynamic> data,
  ) => answer('updateOffer', (id: offer, data: data));

  @override
  Future<Response<dynamic>> setOfferPaused(
    int shop,
    int offer, {
    required int version,
    required bool paused,
  }) => answer('setOfferPaused', (id: offer, version: version, paused: paused));

  @override
  Future<Response<dynamic>> coupons(int shop, int offer, int page) =>
      answer('coupons', (offer: offer, page: page));

  @override
  Future<Response<dynamic>> createCoupons(
    int shop,
    int offer, {
    required String idempotencyKey,
    required int quantity,
    required int maxUses,
    String? code,
  }) => answer('createCoupons', (
    offer: offer,
    idempotencyKey: idempotencyKey,
    quantity: quantity,
    maxUses: maxUses,
    code: code,
  ));

  @override
  Future<Response<dynamic>> setCouponActive(
    int shop,
    int offer,
    int coupon, {
    required int version,
    required bool active,
  }) => answer('setCouponActive', (
    offer: offer,
    coupon: coupon,
    version: version,
    active: active,
  ));
}

/// An offer of store 1 as the API answers it: approved, running since
/// yesterday for a month, in branch 1, unless told otherwise.
Map<String, dynamic> offerJson({
  int id = 1,
  String title = 'Rentrée scolaire',
  String conditions = "Sur tout l'achat",
  String type = 'percentage',
  int? value = 1500,
  int? productId,
  int? buyQuantity,
  int? freeQuantity,
  List<Map<String, dynamic>>? items,
  bool couponRequired = false,
  int minimumMinor = 0,
  int? capMinor,
  List<int> branchIds = const [1],
  String status = 'approved',
  String? reviewReason,

  /// Only approved offers have one, as in the API.
  int? coinCost = 50,
  int version = 1,
  DateTime? pausedAt,
  DateTime? startsAt,
  DateTime? endsAt,
  bool withinSchedule = true,
}) {
  final now = DateTime.now();
  return {
    'id': id,
    'shop_id': 1,
    'title': title,
    'conditions': conditions,
    'type': type,
    'value': value,
    'coupon_required': couponRequired,
    'coin_cost': status == 'approved' ? coinCost : null,
    'minimum_minor': minimumMinor,
    'cap_minor': capMinor,
    'timezone': 'Africa/Algiers',
    'weekly_windows': <Object>[],
    'blackout_dates': <Object>[],
    'within_schedule': withinSchedule,
    'input_mode': switch (type) {
      'descriptive' => 'manual',
      'percentage' || 'fixed' => 'purchase_total',
      _ => 'items',
    },
    'stackable': false,
    'product_id': productId,
    'buy_quantity': buyQuantity,
    'free_quantity': freeQuantity,
    'bundle_items': ?items,
    'items': ?items,
    'starts_at': apiDate(startsAt ?? now.subtract(const Duration(days: 1))),
    'ends_at': apiDate(endsAt ?? now.add(const Duration(days: 30))),
    'status': status,
    'review_reason': reviewReason,
    'version': version,
    'paused_at': pausedAt == null ? null : apiDate(pausedAt),
    'total_limit': null,
    'member_limit': null,
    'branch_ids': branchIds,
    'created_at': '2026-11-20T10:00:00.000000Z',
    'updated_at': '2026-11-20T10:00:00.000000Z',
  };
}

/// 15% off the bill and a special price on the mouse (live), then
/// "Black Friday", waiting for review.
List<Map<String, dynamic>> defaultOffers() => [
  offerJson(),
  offerJson(
    id: 2,
    title: 'Souris à prix réduit',
    type: 'special_price',
    value: 290000,
    productId: 2,
    conditions: 'Dans la limite des stocks',
  ),
  offerJson(
    id: 3,
    title: 'Black Friday',
    type: 'fixed',
    value: 100000,
    status: 'pending',
  ),
];

/// GET store/shops/1/offers: [offers] (the default three if null).
Response<dynamic> offersResponse([List<Map<String, dynamic>>? offers]) =>
    pageResponse(offers ?? defaultOffers());

/// A coupon code of an offer as the API answers it.
Map<String, dynamic> couponJson({
  int id = 1,
  String code = 'CP-7K2M9QXA',
  int maxUses = 1,
  int usedCount = 0,
  bool active = true,
  int version = 1,
}) => {
  'id': id,
  'code': code,
  'max_uses': maxUses,
  'used_count': usedCount,
  'remaining_uses': maxUses - usedCount,
  'active': active,
  'version': version,
};
