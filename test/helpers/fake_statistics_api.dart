import 'package:discount_shop/features/statistics/model/statistics_api.dart';
import 'package:dio/dio.dart';

import 'fake_api.dart';

/// A [StatisticsApi] that answers from [answers] (see [FakeApi]): the
/// statistics of [statisticsJson] unless told otherwise.
class FakeStatisticsApi with FakeApi implements StatisticsApi {
  FakeStatisticsApi() {
    answers['statistics'] = (Object? query) => dataResponse(
      statisticsJson(
        group: (query as Map<String, dynamic>?)?['group_by'] as String?,
        page: query?['page'] as int? ?? 1,
      ),
    );
  }

  @override
  Future<Response<dynamic>> statistics(int shop, Map<String, dynamic> query) =>
      answer('statistics', query);
}

/// The figures of one comparison row, or of the whole period.
Map<String, dynamic> figuresJson({
  int transactions = 0,
  int members = 0,
  int repeat = 0,
  double rate = 0,
  int discountMinor = 0,
  int unpriced = 0,
}) => {
  'transactions': transactions,
  'unique_members': members,
  'repeat_members': repeat,
  'repeat_rate_percent': rate,
  'total_discount_minor': discountMinor,
  'unpriced_transactions': unpriced,
};

/// The last 30 days as the API answers them: 42 transactions by 30
/// members (8 came back), 12 500 DA of discounts, busiest at 18:00. The
/// comparison ([group]: offer or branch) has two rows on [page] 1, and a
/// third on page 2 when there are two [pages], unless [rows] says otherwise.
Map<String, dynamic> statisticsJson({
  String? group,
  int page = 1,
  int pages = 1,
  int transactions = 42,
  int unpriced = 0,
  List<Map<String, dynamic>>? rows,
}) {
  final hourly = [
    for (var hour = 0; hour < 24; hour++)
      {
        'hour': hour,
        'transactions': transactions == 0
            ? 0
            : switch (hour) {
                18 => 12,
                12 => 9,
                10 => 7,
                _ => hour >= 9 && hour <= 21 ? 1 : 0,
              },
      },
  ];
  final byBranch = group == 'branch';
  return {
    'currency': 'DZD',
    'period': {
      'from': '2026-11-11',
      'to': '2026-12-10',
      'timezone': 'Africa/Algiers',
    },
    'summary': figuresJson(
      transactions: transactions,
      members: transactions == 0 ? 0 : 30,
      repeat: transactions == 0 ? 0 : 8,
      rate: transactions == 0 ? 0 : 26.67,
      discountMinor: transactions == 0 ? 0 : 1250000,
      unpriced: unpriced,
    ),
    'hourly': hourly,
    'peak_hours': transactions == 0 ? <int>[] : [18],
    'breakdown': group == null
        ? null
        : {
            'group_by': group,
            'data':
                rows ??
                (page == 1
                    ? [
                        {
                          'id': 1,
                          'name': byBranch
                              ? 'Agence Centre'
                              : 'Rentrée scolaire',
                          ...figuresJson(
                            transactions: 25,
                            members: 20,
                            discountMinor: 800000,
                          ),
                        },
                        {
                          'id': 2,
                          'name': byBranch ? 'Agence Gare' : null,
                          ...figuresJson(
                            transactions: 12,
                            members: 9,
                            discountMinor: 300000,
                          ),
                        },
                      ]
                    : [
                        {
                          'id': 3,
                          'name': byBranch
                              ? 'Agence Plage'
                              : 'Souris à prix réduit',
                          ...figuresJson(
                            transactions: 5,
                            members: 4,
                            discountMinor: 150000,
                          ),
                        },
                      ]),
            'pagination': {
              'current_page': page,
              'per_page': 20,
              'total': rows?.length ?? pages + 1,
              'total_pages': rows == null ? pages : 1,
            },
          },
  };
}
