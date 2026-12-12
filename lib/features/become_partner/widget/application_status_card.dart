import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/store_application_model.dart';

/// The latest business application: under review, accepted, or refused
/// with the reviewer's reason.
class ApplicationStatusCard extends StatelessWidget {
  const ApplicationStatusCard({super.key, required this.application});

  final StoreApplicationModel application;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final (icon, color, title, text) = switch (application.status) {
      ApplicationStatus.pending => (
        Icons.hourglass_top_rounded,
        AppColors.warning,
        t('application_pending_title'),
        t('application_pending_text'),
      ),
      ApplicationStatus.approved => (
        Icons.verified_outlined,
        AppColors.success,
        t('application_approved_title'),
        t('application_approved_text'),
      ),
      ApplicationStatus.rejected => (
        Icons.cancel_outlined,
        AppColors.error,
        t('application_rejected_title'),
        t('application_rejected_text'),
      ),
    };
    final reason = application.status == ApplicationStatus.rejected
        ? application.reason
        : null;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  text,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14.sp,
                    height: 1.45,
                  ),
                ),
                if (reason != null) ...[
                  SizedBox(height: 10.h),
                  Text(
                    t('review_reason'),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    reason,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.sp,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
