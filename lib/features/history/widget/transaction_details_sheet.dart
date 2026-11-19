import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/redemption_model.dart';
import 'transaction_card.dart';

/// A discount applied to a purchase, in full: when and where, the products,
/// the amounts, the coupon, and why it was cancelled. Pops with true when
/// the partner asks to cancel it ([canCancel]).
class TransactionDetailsSheet extends StatelessWidget {
  const TransactionDetailsSheet({
    super.key,
    required this.redemption,
    this.branchName,
    this.canCancel = false,
  });

  final RedemptionModel redemption;
  final String? branchName;

  /// Shows "Cancel this discount".
  final bool canCancel;

  static Future<bool> show(
    BuildContext context, {
    required RedemptionModel redemption,
    String? branchName,
    bool canCancel = false,
  }) async {
    final cancel = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => TransactionDetailsSheet(
        redemption: redemption,
        branchName: branchName,
        canCancel: canCancel,
      ),
    );
    return cancel ?? false;
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final currency = t('currency');
    String price(int minor) => '${minor.fromMinor.asPrice} $currency';
    final purchase = redemption.purchaseMinor;
    final discount = redemption.discountMinor;
    final paid = redemption.paidMinor;
    final reason = redemption.cancellationReason;

    Widget line(String label, String value, {bool strong = false}) => Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: strong ? AppColors.textPrimary : AppColors.textSecondary,
                fontSize: 15.sp,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: strong ? AppColors.primary : AppColors.textPrimary,
                fontSize: strong ? 17.sp : 15.sp,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.boxBorder,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Text(
                redemption.offerTitle,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                [
                  '${TransactionCard.dateLabel(context, redemption.createdAt)} · '
                      '${TransactionCard.timeLabel(context, redemption.createdAt)}',
                  ?branchName,
                ].join(' · '),
                style: TextStyle(color: AppColors.textMuted, fontSize: 14.sp),
              ),
              if (redemption.isCancelled) ...[
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    [
                      t('transaction_cancelled_label'),
                      if (reason != null && reason.trim().isNotEmpty)
                        reason.trim(),
                    ].join(': '),
                    style: TextStyle(
                      color: AppColors.error,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
              if (redemption.lines.isNotEmpty) ...[
                SizedBox(height: 16.h),
                for (final item in redemption.lines)
                  line(
                    '${'${item.quantity}'.ltrIsolated} × ${item.productName}',
                    price(item.lineTotalMinor),
                  ),
                Divider(height: 20.h, color: AppColors.divider),
              ] else
                SizedBox(height: 12.h),
              if (purchase != null) line(t('purchase'), price(purchase)),
              if (discount != null) line(t('discount'), price(-discount)),
              if (discount == null) line(t('discount'), t('benefit_given')),
              if (paid != null) line(t('to_pay'), price(paid), strong: true),
              if (redemption.couponCode case final code?)
                line(t('coupon_code'), code.ltrIsolated),
              if (canCancel && redemption.isCancellable) ...[
                SizedBox(height: 20.h),
                OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.error),
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                  icon: const Icon(Icons.undo_rounded),
                  label: Text(t('cancel_transaction')),
                ),
                SizedBox(height: 6.h),
                Text(
                  t('cancel_window_hint'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
