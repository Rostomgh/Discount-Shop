import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/staff_model.dart';
import 'staff_status_chip.dart';

/// One staff member: their initials, name, email, status, and how many
/// permissions and branches they have. Tapping it opens their access.
class StaffCard extends StatelessWidget {
  const StaffCard({
    super.key,
    required this.member,
    this.onTap,
    this.isYou = false,
  });

  final StaffModel member;

  /// Null for a member that can't be changed here (the partner themself).
  final VoidCallback? onTap;

  /// The member is the signed-in partner.
  final bool isYou;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final radius = BorderRadius.circular(16.r);
    final revoked = member.status == StaffStatus.revoked;
    final summary = t('staff_access_summary')
        .replaceAll('{permissions}', '${member.permissions.length}'.ltrIsolated)
        .replaceAll('{branches}', '${member.branchIds.length}'.ltrIsolated);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: revoked ? 0.6 : 1,
      child: Material(
        color: AppColors.white,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 10.w, 12.h),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                Container(
                  width: 44.w,
                  height: 44.w,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.chipBackground,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    member.initials,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              isYou
                                  ? '${member.name} (${t('staff_you')})'
                                  : member.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          StaffStatusChip(status: member.status),
                        ],
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        member.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13.sp,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.icon,
                    size: 22.w,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
