import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Pending review" or "Rejected" for a product an administrator hasn't
/// approved; nothing for approved products.
class ProductStatusChip extends StatelessWidget {
  const ProductStatusChip({super.key, required this.status});

  /// pending, approved or rejected.
  final String status;

  @override
  Widget build(BuildContext context) {
    if (status == 'approved') return const SizedBox.shrink();
    final rejected = status == 'rejected';
    final color = rejected ? AppColors.error : AppColors.warning;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        AppLocalization.translateKey(
          context,
          rejected ? 'product_status_rejected' : 'product_status_pending',
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
