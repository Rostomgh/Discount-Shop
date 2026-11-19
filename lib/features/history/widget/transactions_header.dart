import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Recent transactions" (or the chosen day) with their number, and "All
/// days" to remove the day filter.
class TransactionsHeader extends StatelessWidget {
  const TransactionsHeader({
    super.key,
    this.date,
    this.total,
    this.onClearDate,
  });

  /// The day shown; null for every day.
  final DateTime? date;

  /// Transactions on every page, once loaded.
  final int? total;
  final VoidCallback? onClearDate;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final date = this.date;
    final total = this.total;
    final locale = Localizations.localeOf(context).languageCode;

    return Row(
      children: [
        Flexible(
          child: Text(
            date == null
                ? t('recent_transactions')
                : (DateFormat.yMMMd(
                    locale,
                  )..useNativeDigits = false).format(date),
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
        if (onClearDate != null)
          TextButton(onPressed: onClearDate, child: Text(t('all_days'))),
      ],
    );
  }
}
