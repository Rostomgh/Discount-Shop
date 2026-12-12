import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/discount_model.dart';

/// The square with what the member gets ("-15%", "2+1", a gift icon...),
/// blue while members can use the discount, gray otherwise.
class DiscountValueBox extends StatelessWidget {
  const DiscountValueBox({super.key, required this.discount});

  final DiscountModel discount;

  @override
  Widget build(BuildContext context) {
    final label = discount.valueLabel(
      AppLocalization.translateKey(context, 'currency'),
    );
    final live = discount.isLive;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 64.w,
      height: 64.w,
      padding: EdgeInsets.all(6.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: live
              ? const [AppColors.primaryLight, AppColors.primary]
              : const [AppColors.hint, AppColors.icon],
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: label.isEmpty
          ? Icon(
              Icons.card_giftcard_rounded,
              color: AppColors.white,
              size: 28.w,
            )
          : FittedBox(
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
