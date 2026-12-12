import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "New password" and where the code was sent.
class ResetPasswordHeader extends StatelessWidget {
  const ResetPasswordHeader({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Column(
      children: [
        Text(
          t('reset_password_title'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 23.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 10.h),
        Text.rich(
          TextSpan(
            text: t('reset_code_sent'),
            children: [
              TextSpan(
                // Isolated so the address stays in order inside Arabic text.
                text: ' ${email.ltrIsolated}',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 15.sp,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
