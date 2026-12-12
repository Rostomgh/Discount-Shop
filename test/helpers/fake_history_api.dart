import 'dart:convert';

import 'package:discount_shop/features/history/model/history_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';

/// A [HistoryApi] that answers from [answers] (see [FakeApi]). Starts with
/// the redemptions of [defaultRedemptions].
class FakeHistoryApi with FakeApi implements HistoryApi {
  FakeHistoryApi() {
    answers['redemptions'] = redemptionsResponse();
    answers['export'] = csvResponse(exportCsv);
  }

  @override
  Future<Response<dynamic>> redemptions(
    int shop, {
    required int page,
    Map<String, dynamic> filter = const {},
  }) => answer('redemptions', (page: page, filter: filter));

  @override
  Future<Response<dynamic>> export(int shop, Map<String, dynamic> filter) =>
      answer('export', filter);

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

/// A redemption as the export answers it, under the CSV's header.
const exportCsv =
    'id,shop_id,branch_id,offer_id,status,purchase_minor,discount_minor,'
    'coins_spent,coins_returned,coin_return_status,created_at,cancelled_at\n'
    '9d4c1f6e-0001-4000-8000-000000000001,1,1,1,completed,250000,37500,1,0,'
    ',2026-12-10T09:00:00.000000Z,\n';

/// A file the API sends ([text] in UTF-8), as DioHelper.download gets it.
Response<dynamic> csvResponse(String text) => Response(
  requestOptions: RequestOptions(),
  statusCode: 200,
  data: utf8.encode(text),
);

/// A JSON error answer as DioHelper.download gets it: in bytes.
Response<dynamic> bytesError(int status, Map<String, dynamic> body) => Response(
  requestOptions: RequestOptions(),
  statusCode: status,
  data: utf8.encode(jsonEncode(body)),
);
