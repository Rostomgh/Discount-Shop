import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/gradient_button.dart';
import '../../history/model/redemption_model.dart';

/// "Discount applied": what the purchase cost, the discount, and what the
/// member pays.
class RedemptionResultDialog extends StatelessWidget {
  const RedemptionResultDialog({super.key, required this.redemption});

  final RedemptionModel redemption;

  static Future<void> show(BuildContext context, RedemptionModel redemption) =>
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => RedemptionResultDialog(redemption: redemption),
      );

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final currency = t('currency');
    final purchase = redemption.purchaseMinor;
    final discount = redemption.discountMinor;
    final paid = redemption.paidMinor;

    Widget line(String label, String value, {bool strong = false}) => Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: strong ? AppColors.textPrimary : AppColors.textSecondary,
                fontSize: strong ? 16.sp : 15.sp,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: strong ? AppColors.primary : AppColors.textPrimary,
              fontSize: strong ? 20.sp : 15.sp,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );

    return AlertDialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
      icon: Container(
        width: 60.w,
        height: 60.w,
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.check_rounded, color: AppColors.success, size: 34.w),
      ),
      title: Text(
        t('discount_applied'),
        textAlign: TextAlign.center,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20.sp,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            redemption.offerTitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 15.sp),
          ),
          SizedBox(height: 14.h),
          if (purchase != null)
            line(t('purchase'), '${purchase.fromMinor.asPrice} $currency'),
          if (discount != null)
            line(t('discount'), '${(-discount).fromMinor.asPrice} $currency'),
          if (paid != null)
            line(
              t('to_pay'),
              '${paid.fromMinor.asPrice} $currency',
              strong: true,
            ),
        ],
      ),
      actionsPadding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      actions: [
        GradientButton(
          text: t('done'),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
