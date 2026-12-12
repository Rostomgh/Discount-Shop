import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/widgets/pulsing.dart';

/// Gray pulsing blocks (the figures, the chart, the comparison) while the
/// statistics load.
class StatisticsSkeleton extends StatelessWidget {
  const StatisticsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(double height) => Container(
      height: height,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.divider),
      ),
    );
    Widget pair() => Row(
      children: [
        Expanded(child: block(118.h)),
        SizedBox(width: 12.w),
        Expanded(child: block(118.h)),
      ],
    );

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      child: Pulsing(
        child: Column(
          children: [
            pair(),
            SizedBox(height: 12.h),
            pair(),
            SizedBox(height: 20.h),
            block(210.h),
            SizedBox(height: 20.h),
            for (var i = 0; i < 3; i++) ...[
              block(86.h),
              SizedBox(height: 10.h),
            ],
          ],
        ),
      ),
    );
  }
}
