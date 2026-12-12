import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/history_filter_model.dart';

/// "Recent transactions" (or the chosen period) with their number, the
/// other filters under it, and "Clear filters" to remove them.
class TransactionsHeader extends StatelessWidget {
  const TransactionsHeader({
    super.key,
    this.filter = const HistoryFilterModel(),
    this.branchName,
    this.discountTitle,
    this.total,
    this.onClear,
  });

  final HistoryFilterModel filter;

  /// The name of the filter's branch.
  final String? branchName;

  /// The title of the filter's discount.
  final String? discountTitle;

  /// Transactions on every page, once loaded.
  final int? total;

  /// Removes the filters; null while there are none.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final total = this.total;
    final locale = Localizations.localeOf(context).languageCode;
    final title = switch (filter.period(DateTime.now())) {
      HistoryPeriod.all => t('recent_transactions'),
      HistoryPeriod.today => t('today'),
      HistoryPeriod.yesterday => t('yesterday'),
      HistoryPeriod.week => t('period_week'),
      HistoryPeriod.month => t('period_month'),
      HistoryPeriod.custom => filter.datesLabel(locale),
    };
    final details = [
      if (filter.status case final status?) t('redemption_${status.name}'),
      if (filter.branchId != null) branchName ?? t('branch'),
      if (filter.offerId != null) discountTitle ?? t('filter_discount'),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (total != null) ...[
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: AppColors.chipBackground,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  '$total'.ltrIsolated,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            const Spacer(),
            if (onClear != null)
              TextButton(onPressed: onClear, child: Text(t('clear_filters'))),
          ],
        ),
        if (details.isNotEmpty)
          Text(
            details,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13.sp),
          ),
      ],
    );
  }
}
