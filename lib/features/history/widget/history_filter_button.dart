import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// Round button that opens the history's filters: blue, with how many are
/// chosen, while some are.
class HistoryFilterButton extends StatelessWidget {
  const HistoryFilterButton({super.key, required this.count, this.onPressed});

  /// How many filters are chosen.
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = AppLocalization.translateKey(context, 'filters');
    final active = count > 0;
    final size = 48.w;

    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: label,
        value: active ? '$count' : null,
        excludeSemantics: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: active ? AppColors.primary : AppColors.white,
              shape: CircleBorder(
                side: BorderSide(
                  color: active ? AppColors.primary : AppColors.border,
                ),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Icon(
                    Icons.tune_rounded,
                    color: active ? AppColors.white : AppColors.textSecondary,
                    size: 22.w,
                  ),
                ),
              ),
            ),
            if (active)
              PositionedDirectional(
                top: -3.h,
                end: -3.w,
                child: Container(
                  constraints: BoxConstraints(minWidth: 20.w),
                  padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: AppColors.warning,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: AppColors.white, width: 2),
                  ),
                  child: Text(
                    '$count'.ltrIsolated,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
