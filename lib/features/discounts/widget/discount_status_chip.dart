import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Live", "Pending review", "Paused"... in the status color.
class DiscountStatusChip extends StatelessWidget {
  const DiscountStatusChip({super.key, required this.status});

  final DiscountStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (status) {
      DiscountStatus.live => (AppColors.success, Icons.check_circle_rounded),
      DiscountStatus.scheduled => (AppColors.primary, Icons.schedule_rounded),
      DiscountStatus.paused => (
        AppColors.textMuted,
        Icons.pause_circle_rounded,
      ),
      DiscountStatus.pending => (
        AppColors.warning,
        Icons.hourglass_top_rounded,
      ),
      DiscountStatus.expired => (AppColors.textMuted, Icons.event_busy_rounded),
      DiscountStatus.rejected => (AppColors.error, Icons.cancel_rounded),
      DiscountStatus.suspended => (AppColors.error, Icons.block_rounded),
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 13.w),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              AppLocalization.translateKey(
                context,
                'discount_status_${status.name}',
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
