import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Active", "Waiting for sign-up" or "Access removed", in the status
/// color.
class StaffStatusChip extends StatelessWidget {
  const StaffStatusChip({super.key, required this.status});

  final StaffStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      StaffStatus.active => AppColors.success,
      StaffStatus.pending => AppColors.warning,
      StaffStatus.revoked => AppColors.textMuted,
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        AppLocalization.translateKey(context, 'staff_status_${status.name}'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
