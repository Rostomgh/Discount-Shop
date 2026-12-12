import '../../../shared/utils/paginated.dart';

/// The figures of the statistics, for the whole period or one row of the
/// comparison. Only completed redemptions count.
class StatisticsFiguresModel {
  const StatisticsFiguresModel({
    this.transactions = 0,
    this.uniqueMembers = 0,
    this.repeatMembers = 0,
    this.repeatRatePercent = 0,
    this.totalDiscountMinor = 0,
    this.unpricedTransactions = 0,
  });

  factory StatisticsFiguresModel.fromJson(Map<String, dynamic> json) {
    int count(String key) => (json[key] as num?)?.toInt() ?? 0;
    return StatisticsFiguresModel(
      transactions: count('transactions'),
      uniqueMembers: count('unique_members'),
      repeatMembers: count('repeat_members'),
      repeatRatePercent: (json['repeat_rate_percent'] as num?)?.toDouble() ?? 0,
      totalDiscountMinor: count('total_discount_minor'),
      unpricedTransactions: count('unpriced_transactions'),
    );
  }

  /// Discounts applied.
  final int transactions;

  /// Members who used at least one.
  final int uniqueMembers;

  /// Members who used two or more in the period.
  final int repeatMembers;

  /// [repeatMembers] out of [uniqueMembers], e.g. 26.67.
  final double repeatRatePercent;

  /// What the members saved, in centimes.
  final int totalDiscountMinor;

  /// Transactions without a purchase amount (descriptive discounts), left
  /// out of [totalDiscountMinor].
  final int unpricedTransactions;
}

/// One row of the comparison: a branch or a discount ([name] is null when
/// it was deleted).
class StatisticsRowModel {
  const StatisticsRowModel({
    required this.id,
    this.name,
    required this.figures,
  });

  factory StatisticsRowModel.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    return StatisticsRowModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: name is String && name.trim().isNotEmpty ? name.trim() : null,
      figures: StatisticsFiguresModel.fromJson(json),
    );
  }

  final int id;
  final String? name;
  final StatisticsFiguresModel figures;
}

/// GET store/shops/{shop}/redemptions/statistics: the figures of the days
/// [from] to [to], the transactions of each hour of the day, and one page
/// of the comparison ([breakdown], when asked).
class StatisticsModel {
  const StatisticsModel({
    required this.from,
    required this.to,
    this.summary = const StatisticsFiguresModel(),
    this.hourly = const [],
    this.peakHours = const [],
    this.breakdown,
  });

  factory StatisticsModel.fromJson(Map<String, dynamic> json) {
    final period = json['period'];
    DateTime? day(String key) => period is Map && period[key] is String
        ? DateTime.tryParse(period[key] as String)
        : null;
    final summary = json['summary'];
    final hours = List<int>.filled(24, 0);
    final hourly = json['hourly'];
    if (hourly is List) {
      for (final row in hourly.whereType<Map<dynamic, dynamic>>()) {
        final hour = (row['hour'] as num?)?.toInt();
        if (hour != null && hour >= 0 && hour < 24) {
          hours[hour] = (row['transactions'] as num?)?.toInt() ?? 0;
        }
      }
    }
    final peak = json['peak_hours'];
    final breakdown = json['breakdown'];
    final today = DateTime.now();
    return StatisticsModel(
      from: day('from') ?? today,
      to: day('to') ?? today,
      summary: summary is Map<String, dynamic>
          ? StatisticsFiguresModel.fromJson(summary)
          : const StatisticsFiguresModel(),
      hourly: hours,
      peakHours: [
        if (peak is List)
          for (final hour in peak)
            if (hour is num) hour.toInt(),
      ],
      breakdown: breakdown is Map<String, dynamic>
          ? Paginated.fromJson(breakdown, StatisticsRowModel.fromJson)
          : null,
    );
  }

  /// The first and the last day counted (Algeria's dates).
  final DateTime from;
  final DateTime to;
  final StatisticsFiguresModel summary;

  /// Transactions started at each hour of the day: 24 counts, from 0:00
  /// (Algeria's time).
  final List<int> hourly;

  /// The hours with the most transactions; empty when there are none.
  final List<int> peakHours;
  final Paginated<StatisticsRowModel>? breakdown;
}
