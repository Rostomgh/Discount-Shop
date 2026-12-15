import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/coin_cost_label.dart';
import '../model/discount_model.dart';
import 'discount_status_chip.dart';
import 'discount_value_box.dart';

/// One discount: what it gives, its title and conditions, its status and
/// dates, and a switch to pause it. Tapping it opens it for editing
/// ([onTap]); [onCoupons] opens its coupon codes.
class DiscountCard extends StatelessWidget {
  const DiscountCard({
    super.key,
    required this.discount,
    this.busy = false,
    this.onPausedChanged,
    this.onTap,
    this.onCoupons,
  });

  final DiscountModel discount;

  /// It is being paused or reactivated.
  final bool busy;

  /// Null hides the switch (the partner may not change discounts).
  final ValueChanged<bool>? onPausedChanged;
  final VoidCallback? onTap;
  final VoidCallback? onCoupons;

  String _dates(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final locale = Localizations.localeOf(context).languageCode;
    String date(DateTime d) =>
        (DateFormat.yMMMd(locale)..useNativeDigits = false).format(d);

    if (discount.isExpired) {
      return '${t('discount_ended')} ${date(discount.endsAt)}';
    }
    if (!discount.hasStarted) {
      return '${t('discount_starts')} ${date(discount.startsAt)}';
    }
    return '${t('valid_until')} ${date(discount.endsAt)}';
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    const duration = Duration(milliseconds: 250);
    final status = discount.displayStatus;
    final dimmed = !discount.isLive;
    final reason = discount.reviewReason;
    final showReason =
        reason != null &&
        reason.trim().isNotEmpty &&
        (status == DiscountStatus.rejected ||
            status == DiscountStatus.suspended);
    // Reactivating needs an approved discount that isn't over.
    final canSwitch =
        !busy &&
        !discount.isExpired &&
        (discount.isApproved || !discount.isPaused);

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(18.r),
        onTap: onTap,
        child: Ink(
          padding: EdgeInsetsDirectional.fromSTEB(14.w, 14.h, 6.w, 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(color: AppColors.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DiscountValueBox(discount: discount),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: AnimatedOpacity(
                      duration: duration,
                      opacity: dimmed ? 0.7 : 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            discount.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (discount.conditions.isNotEmpty) ...[
                            SizedBox(height: 3.h),
                            Text(
                              discount.conditions,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 13.sp,
                              ),
                            ),
                          ],
                          SizedBox(height: 8.h),
                          DiscountStatusChip(status: status),
                          // Rejected and suspended ones have no cost.
                          if (discount.isApproved ||
                              discount.status == 'pending') ...[
                            SizedBox(height: 6.h),
                            CoinCostLabel(coins: discount.coinCost),
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (onPausedChanged != null)
                    SizedBox(
                      width: 56.w,
                      child: busy
                          ? Padding(
                              padding: EdgeInsets.all(14.w),
                              child: const CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : Switch(
                              value: !discount.isPaused,
                              onChanged: canSwitch
                                  ? (on) => onPausedChanged!(!on)
                                  : null,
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
              if (showReason) ...[
                SizedBox(height: 10.h),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: 8.w),
                  child: Text(
                    '${t('review_reason')} $reason',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.error, fontSize: 13.sp),
                  ),
                ),
              ],
              SizedBox(height: 10.h),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    color: AppColors.textSecondary,
                    size: 15.w,
                  ),
                  SizedBox(width: 5.w),
                  Flexible(
                    child: Text(
                      _dates(context),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
                  if (onCoupons != null) ...[
                    const Spacer(),
                    TextButton.icon(
                      onPressed: onCoupons,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.primary,
                      ),
                      icon: Icon(
                        Icons.confirmation_number_outlined,
                        size: 18.w,
                      ),
                      label: Text(
                        t('coupon_codes'),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
