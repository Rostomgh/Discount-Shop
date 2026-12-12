import 'package:flutter/material.dart' show DateUtils;

import '../../../core/constant/enums.dart';
import '../../../core/extensions/date.dart';
import 'redemption_model.dart';

/// What the history shows: the days from [from] to [to] (one day when they
/// are the same, every day when both are null), the completed or cancelled
/// ones ([status]), one branch and one discount. The default shows
/// everything.
class HistoryFilterModel {
  const HistoryFilterModel({
    this.from,
    this.to,
    this.status,
    this.branchId,
    this.offerId,
  });

  /// The first and the last day shown, both included (dates only).
  final DateTime? from;
  final DateTime? to;
  final RedemptionStatus? status;
  final int? branchId;

  /// The discount (the API's offer) the transactions applied.
  final int? offerId;

  bool get isEmpty =>
      from == null &&
      to == null &&
      status == null &&
      branchId == null &&
      offerId == null;

  /// How many filters are chosen (the period counts as one).
  int get count =>
      (from != null || to != null ? 1 : 0) +
      (status != null ? 1 : 0) +
      (branchId != null ? 1 : 0) +
      (offerId != null ? 1 : 0);

  bool get isOneDay =>
      from != null && to != null && DateUtils.isSameDay(from, to);

  /// The same filter for the days [from] to [to] (every day when null).
  HistoryFilterModel withPeriod(DateTime? from, DateTime? to) =>
      HistoryFilterModel(
        from: from == null ? null : DateUtils.dateOnly(from),
        to: to == null ? null : DateUtils.dateOnly(to),
        status: status,
        branchId: branchId,
        offerId: offerId,
      );

  HistoryFilterModel withStatus(RedemptionStatus? status) => HistoryFilterModel(
    from: from,
    to: to,
    status: status,
    branchId: branchId,
    offerId: offerId,
  );

  HistoryFilterModel withBranch(int? branchId) => HistoryFilterModel(
    from: from,
    to: to,
    status: status,
    branchId: branchId,
    offerId: offerId,
  );

  /// The same filter for one discount (every discount when null).
  HistoryFilterModel withOffer(int? offerId) => HistoryFilterModel(
    from: from,
    to: to,
    status: status,
    branchId: branchId,
    offerId: offerId,
  );

  /// The same filter for [period], counted back from [today].
  HistoryFilterModel withPreset(HistoryPeriod period, DateTime today) {
    final day = DateUtils.dateOnly(today);
    DateTime back(int days) => DateUtils.addDaysToDate(day, -days);
    return switch (period) {
      HistoryPeriod.all || HistoryPeriod.custom => withPeriod(null, null),
      HistoryPeriod.today => withPeriod(day, day),
      HistoryPeriod.yesterday => withPeriod(back(1), back(1)),
      HistoryPeriod.week => withPeriod(back(6), day),
      HistoryPeriod.month => withPeriod(back(29), day),
    };
  }

  /// Which of the offered periods the days are, as of [today]; custom for
  /// other dates.
  HistoryPeriod period(DateTime today) {
    if (from == null && to == null) return HistoryPeriod.all;
    for (final preset in const [
      HistoryPeriod.today,
      HistoryPeriod.yesterday,
      HistoryPeriod.week,
      HistoryPeriod.month,
    ]) {
      final days = withPreset(preset, today);
      if (days.from == from && days.to == to) return preset;
    }
    return HistoryPeriod.custom;
  }

  /// The query of GET store/shops/{shop}/redemptions, and of its export.
  Map<String, dynamic> toQuery() {
    final from = this.from;
    final to = this.to;
    return {
      if (isOneDay)
        'date': from!.asApiDay
      else ...{
        if (from != null) 'from': from.asApiDay,
        if (to != null) 'to': to.asApiDay,
      },
      if (status != null) 'status': status!.name,
      if (branchId != null) 'branch_id': branchId,
      if (offerId != null) 'offer_id': offerId,
    };
  }

  /// Whether [redemption] (e.g. one just applied) belongs to the list.
  bool includes(RedemptionModel redemption) {
    final day = DateUtils.dateOnly(redemption.createdAt);
    final from = this.from;
    final to = this.to;
    if (from != null && day.isBefore(from)) return false;
    if (to != null && day.isAfter(to)) return false;
    if (status != null && redemption.status != status!.name) return false;
    if (branchId != null && redemption.branchId != branchId) return false;
    return offerId == null || redemption.offerId == offerId;
  }

  /// The days written for [locale] (see [daysLabel]); empty for every day.
  String datesLabel(String locale) {
    final from = this.from;
    final to = this.to;
    return from == null || to == null ? '' : daysLabel(from, to, locale);
  }

  /// A file name for this history as CSV, e.g.
  /// "transactions_2026-12-01_2026-12-10.csv".
  String get exportName {
    final from = this.from;
    final to = this.to;
    final days = [
      if (from != null) from.asApiDay,
      if (to != null && !isOneDay) to.asApiDay,
    ];
    return '${['transactions', ...days].join('_')}.csv';
  }

  @override
  bool operator ==(Object other) =>
      other is HistoryFilterModel &&
      other.from == from &&
      other.to == to &&
      other.status == status &&
      other.branchId == branchId &&
      other.offerId == offerId;

  @override
  int get hashCode => Object.hash(from, to, status, branchId, offerId);
}
