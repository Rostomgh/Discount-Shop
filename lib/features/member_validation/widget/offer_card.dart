import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/coin_cost_label.dart';
import '../../discounts/model/discount_model.dart';

/// One discount the partner can apply: what it gives, its title, its
/// conditions; the picked one turns blue with a check.
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.offer,
    required this.selected,
    this.onTap,
  });

  final DiscountModel offer;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final radius = BorderRadius.circular(16.r);
    const duration = Duration(milliseconds: 220);
    final label = offer.valueLabel(t('currency'));
    final details = [
      if (offer.conditions.trim().isNotEmpty) offer.conditions.trim(),
      if (offer.minimumMinor > 0)
        t('minimum_purchase_is').replaceAll(
          '{amount}',
          '${offer.minimumMinor.fromMinor.asPrice} ${t('currency')}',
        ),
    ];

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? AppColors.chipBackground : AppColors.white,
          borderRadius: radius,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: selected ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: selected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: duration,
                    constraints: BoxConstraints(minWidth: 58.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary
                          : AppColors.chipBackground,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: label.isEmpty
                        ? Icon(
                            Icons.card_giftcard_rounded,
                            color: selected
                                ? AppColors.white
                                : AppColors.primary,
                            size: 22.w,
                          )
                        : Text(
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            style: TextStyle(
                              color: selected
                                  ? AppColors.white
                                  : AppColors.primary,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        for (final line in details) ...[
                          SizedBox(height: 3.h),
                          Text(
                            line,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                        SizedBox(height: 4.h),
                        CoinCostLabel(coins: offer.coinCost),
                        if (offer.couponRequired) ...[
                          SizedBox(height: 4.h),
                          Row(
                            children: [
                              Icon(
                                Icons.confirmation_number_outlined,
                                color: AppColors.warning,
                                size: 16.w,
                              ),
                              SizedBox(width: 4.w),
                              Flexible(
                                child: Text(
                                  t('coupon_needed'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.warning,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  AnimatedScale(
                    scale: selected ? 1 : 0,
                    duration: duration,
                    curve: Curves.easeOutBack,
                    child: Icon(
                      Icons.check_circle,
                      color: AppColors.primary,
                      size: 24.w,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
