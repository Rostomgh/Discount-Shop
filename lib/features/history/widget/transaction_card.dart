import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/redemption_model.dart';

/// One discount applied to a member's purchase: the discount's title and
/// when on top, what it took off and what the member paid below. A
/// cancelled one is grayed out with a red label.
class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.redemption,
    this.branchName,
    this.onTap,
  });

  final RedemptionModel redemption;

  /// Shown when the store has several branches.
  final String? branchName;
  final VoidCallback? onTap;

  /// "Today", "Yesterday", or a short date like "May 11" / "11 mai".
  static String dateLabel(BuildContext context, DateTime date) {
    final days = DateUtils.dateOnly(
      DateTime.now(),
    ).difference(DateUtils.dateOnly(date)).inDays;
    if (days == 0) return AppLocalization.translateKey(context, 'today');
    if (days == 1) return AppLocalization.translateKey(context, 'yesterday');
    final locale = Localizations.localeOf(context).languageCode;
    // Same digits as the rest of the app, also in Arabic.
    return (DateFormat.MMMd(locale)..useNativeDigits = false).format(date);
  }

  /// "14:32".
  static String timeLabel(BuildContext context, DateTime date) {
    final locale = Localizations.localeOf(context).languageCode;
    return (DateFormat.Hm(locale)..useNativeDigits = false).format(date);
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final currency = t('currency');
    final cancelled = redemption.isCancelled;
    final discount = redemption.discountMinor;
    final paid = redemption.paidMinor;
    final radius = BorderRadius.circular(16.r);
    final branch = branchName;

    return Opacity(
      opacity: cancelled ? 0.65 : 1,
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 16.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AppColors.divider),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        [
                          if (branch != null) branch,
                          if (cancelled) t('transaction_cancelled_label'),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: cancelled
                              ? AppColors.error
                              : AppColors.textMuted,
                          fontSize: 13.sp,
                          fontWeight: cancelled
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '${dateLabel(context, redemption.createdAt)} · '
                      '${timeLabel(context, redemption.createdAt)}',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            redemption.offerTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (paid != null) ...[
                            SizedBox(height: 3.h),
                            Text(
                              '${t('paid')} ${paid.fromMinor.asPrice} $currency',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text(
                      discount == null
                          ? t('benefit_given')
                          : '${(-discount).fromMinor.asPrice} $currency',
                      style: TextStyle(
                        color: cancelled
                            ? AppColors.textMuted
                            : AppColors.primary,
                        fontSize: discount == null ? 14.sp : 18.sp,
                        fontWeight: FontWeight.w700,
                        decoration: cancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
