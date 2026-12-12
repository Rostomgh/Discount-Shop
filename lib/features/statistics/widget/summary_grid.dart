import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/extensions/bidi.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/statistics_model.dart';
import 'figure_tile.dart';

/// The period's figures, two by two: transactions, members, members who
/// came back, and the discounts given.
class SummaryGrid extends StatelessWidget {
  const SummaryGrid({super.key, required this.summary});

  final StatisticsFiguresModel summary;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final gap = SizedBox(width: 12.w);

    Widget row(Widget first, Widget second) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          gap,
          Expanded(child: second),
        ],
      ),
    );

    return Column(
      children: [
        row(
          FigureTile(
            icon: Icons.receipt_long_outlined,
            value: '${summary.transactions}'.ltrIsolated,
            label: t('stat_transactions'),
          ),
          FigureTile(
            icon: Icons.people_alt_outlined,
            value: '${summary.uniqueMembers}'.ltrIsolated,
            label: t('stat_members'),
          ),
        ),
        SizedBox(height: 12.h),
        row(
          FigureTile(
            icon: Icons.replay_rounded,
            value: '${summary.repeatMembers}'.ltrIsolated,
            label: t('stat_repeat_members'),
            caption: t('stat_repeat_rate').replaceAll(
              '{rate}',
              '${summary.repeatRatePercent.round()}%'.ltrIsolated,
            ),
          ),
          FigureTile(
            icon: Icons.savings_outlined,
            value:
                '${summary.totalDiscountMinor.fromMinor.asPrice} '
                '${t('currency')}',
            label: t('stat_discounts_given'),
          ),
        ),
      ],
    );
  }
}
