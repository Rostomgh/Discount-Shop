import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Active", "Pending" or "Suspended" in the status color. [bordered]
/// adds a white ring, for a chip that sits over a picture.
class StoreStatusChip extends StatelessWidget {
  const StoreStatusChip({
    super.key,
    required this.status,
    this.bordered = false,
  });

  /// pending, active or suspended.
  final String status;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'active' => AppColors.success,
      'suspended' => AppColors.error,
      _ => AppColors.warning,
    };

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20.r),
        border: bordered ? Border.all(color: AppColors.white, width: 2) : null,
      ),
      child: Text(
        AppLocalization.translateKey(context, 'store_status_$status'),
        style: TextStyle(
          color: AppColors.white,
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
