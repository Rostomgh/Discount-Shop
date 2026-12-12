import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/functions.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// The account's email, which a store owner adds to their staff to give
/// this account access. Tapping it copies it.
class StaffEmailBox extends StatelessWidget {
  const StaffEmailBox({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Material(
      color: AppColors.chipBackground,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: email));
          if (context.mounted) showToast(context, t('email_copied'));
        },
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
              Icon(
                Icons.alternate_email_rounded,
                color: AppColors.primary,
                size: 18.w,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                Icons.copy_rounded,
                color: AppColors.primary,
                size: 18.w,
                semanticLabel: t('copy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
