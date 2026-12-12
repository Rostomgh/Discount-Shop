import 'package:flutter/material.dart' show DateUtils;

import '../../../core/constant/enums.dart';
import '../../../core/extensions/date.dart';

/// What the statistics cover: the days [from] to [to] (both included), one
/// branch or all ([branchId] null), and how the comparison is made
/// ([group]).
class StatisticsFilterModel {
  const StatisticsFilterModel({
    required this.period,
    required this.from,
    required this.to,
    this.branchId,
    this.group = StatisticsGroup.offer,
  });

  /// [period] up to [today] ([StatisticsPeriod.custom] counts as the last
  /// 30 days, as the API does without dates).
  factory StatisticsFilterModel.of(
    StatisticsPeriod period,
    DateTime today, {
    int? branchId,
    StatisticsGroup group = StatisticsGroup.offer,
  }) {
    final day = DateUtils.dateOnly(today);
    final days = period == StatisticsPeriod.custom
        ? StatisticsPeriod.month.days
        : period.days;
    return StatisticsFilterModel(
      period: period,
      from: DateUtils.addDaysToDate(day, 1 - days),
      to: day,
      branchId: branchId,
      group: group,
    );
  }

  /// The most days the API counts at once.
  static const int maxDays = 366;

  final StatisticsPeriod period;
  final DateTime from;
  final DateTime to;
  final int? branchId;
  final StatisticsGroup group;

  /// How many days [from] to [to] are, both included.
  static int daysBetween(DateTime from, DateTime to) =>
      DateTime.utc(
        to.year,
        to.month,
        to.day,
      ).difference(DateTime.utc(from.year, from.month, from.day)).inDays +
      1;

  /// The same filter for [period], counted back from [today].
  StatisticsFilterModel withPeriod(StatisticsPeriod period, DateTime today) =>
      StatisticsFilterModel.of(period, today, branchId: branchId, group: group);

  /// The same filter for the days [from] to [to], at most [maxDays].
  StatisticsFilterModel withDays(DateTime from, DateTime to) =>
      StatisticsFilterModel(
        period: StatisticsPeriod.custom,
        from: DateUtils.dateOnly(from),
        to: DateUtils.dateOnly(to),
        branchId: branchId,
        group: group,
      );

  StatisticsFilterModel withBranch(int? branchId) => StatisticsFilterModel(
    period: period,
    from: from,
    to: to,
    branchId: branchId,
    group: group,
  );

  StatisticsFilterModel withGroup(StatisticsGroup group) =>
      StatisticsFilterModel(
        period: period,
        from: from,
        to: to,
        branchId: branchId,
        group: group,
      );

  /// The query of GET store/shops/{shop}/redemptions/statistics for the
  /// comparison's [page].
  Map<String, dynamic> toQuery({int page = 1}) => {
    'from': from.asApiDay,
    'to': to.asApiDay,
    if (branchId != null) 'branch_id': branchId,
    'group_by': group.name,
    if (page > 1) 'page': page,
  };

  @override
  bool operator ==(Object other) =>
      other is StatisticsFilterModel &&
      other.period == period &&
      other.from == from &&
      other.to == to &&
      other.branchId == branchId &&
      other.group == group;

  @override
  int get hashCode => Object.hash(period, from, to, branchId, group);
}
