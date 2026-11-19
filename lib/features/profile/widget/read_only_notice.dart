import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// Why the store's details can't be changed: the store waits for approval
/// or is suspended, or the partner lacks the permission.
class ReadOnlyNotice extends StatelessWidget {
  const ReadOnlyNotice({super.key, required this.status});

  /// The store's status: pending, active or suspended.
  final String status;

  @override
  Widget build(BuildContext context) {
    final key = switch (status) {
      'pending' => 'store_pending_notice',
      'suspended' => 'store_suspended_notice',
      _ => 'store_read_only_notice',
    };

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.chipBackground,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, color: AppColors.primary, size: 20.w),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              AppLocalization.translateKey(context, key),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.sp,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
