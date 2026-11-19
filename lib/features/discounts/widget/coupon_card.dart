import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/discount_model.dart';

/// One coupon code: the code (with a copy button), how many times it was
/// used, and a switch to turn it off.
class CouponCard extends StatelessWidget {
  const CouponCard({
    super.key,
    required this.coupon,
    required this.onCopy,
    required this.onActiveChanged,
    this.busy = false,
  });

  final CouponModel coupon;
  final VoidCallback onCopy;
  final ValueChanged<bool> onActiveChanged;

  /// It is being turned on or off.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final usedUp = coupon.remainingUses == 0;
    final uses = t('coupon_uses')
        .replaceAll('{used}', '${coupon.usedCount}'.ltrIsolated)
        .replaceAll('{max}', '${coupon.maxUses}'.ltrIsolated);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: coupon.active && !usedUp ? 1 : 0.6,
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(14.w, 10.h, 4.w, 10.h),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.chipBackground,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.confirmation_number_outlined,
                color: AppColors.primary,
                size: 20.w,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    usedUp ? '$uses · ${t('coupon_used_up')}' : uses,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: usedUp ? AppColors.error : AppColors.textMuted,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: t('copy_code'),
              onPressed: onCopy,
              icon: Icon(
                Icons.copy_rounded,
                color: AppColors.primary,
                size: 20.w,
              ),
            ),
            SizedBox(
              width: 56.w,
              child: busy
                  ? Padding(
                      padding: EdgeInsets.all(14.w),
                      child: const CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Switch(
                      value: coupon.active,
                      onChanged: onActiveChanged,
                      activeTrackColor: AppColors.primary,
                      inactiveTrackColor: AppColors.divider,
                      inactiveThumbColor: AppColors.white,
                      trackOutlineColor: const WidgetStatePropertyAll(
                        Colors.transparent,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
