import 'package:discount_shop/features/history/model/history_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';

/// A [HistoryApi] that answers from [answers] (see [FakeApi]). Starts with
/// the redemptions of [defaultRedemptions].
class FakeHistoryApi with FakeApi implements HistoryApi {
  FakeHistoryApi() {
    answers['redemptions'] = redemptionsResponse();
  }

  @override
  Future<Response<dynamic>> redemptions(
    int shop, {
    required int page,
    String? date,
  }) => answer('redemptions', (page: page, date: date));

  @override
  Future<Response<dynamic>> cancel(String redemption, String reason) =>
      answer('cancel', (id: redemption, reason: reason));
}

/// A redemption (a discount applied to a member) as the API answers it:
/// 15% off a 2 500 DA purchase in branch 1, five minutes ago, unless told
/// otherwise.
Map<String, dynamic> redemptionJson({
  String id = '9d4c1f6e-0001-4000-8000-000000000001',
  int branchId = 1,
  int offerId = 1,
  String title = 'Rentrée scolaire',
  String type = 'percentage',
  int? purchaseMinor = 250000,
  int? discountMinor = 37500,
  String status = 'completed',
  DateTime? createdAt,
  String? couponCode,
  List<Map<String, dynamic>> lines = const [],
  String? cancellationReason,
}) => {
  'id': id,
  'user_id': 7,
  'branch_id': branchId,
  'offer_id': offerId,
  'purchase_minor': purchaseMinor,
  'discount_minor': discountMinor,
  'offer_snapshot': {'title': title, 'type': type},
  'status': status,
  'cancelled_at': status == 'cancelled' ? apiDate(DateTime.now()) : null,
  'cancellation_reason': cancellationReason,
  'coupon_code': couponCode,
  'coins_spent': 1,
  'lines': lines,
  'created_at': apiDate(
    createdAt ?? DateTime.now().subtract(const Duration(minutes: 5)),
  ),
};

/// The 15% off five minutes ago, and two mice at their special price
/// yesterday.
List<Map<String, dynamic>> defaultRedemptions() => [
  redemptionJson(),
  redemptionJson(
    id: '9d4c1f6e-0002-4000-8000-000000000002',
    offerId: 2,
    title: 'Souris à prix réduit',
    type: 'special_price',
    purchaseMinor: 700000,
    discountMinor: 120000,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    lines: [
      {
        'product_id': 2,
        'product_name': 'Souris sans fil',
        'quantity': 2,
        'unit_price_minor': 350000,
        'line_total_minor': 700000,
      },
    ],
  ),
];

/// GET store/shops/1/redemptions: [redemptions] (the default two if null).
Response<dynamic> redemptionsResponse([
  List<Map<String, dynamic>>? redemptions,
  int page = 1,
  int totalPages = 1,
]) => pageResponse(
  redemptions ?? defaultRedemptions(),
  page: page,
  totalPages: totalPages,
);
