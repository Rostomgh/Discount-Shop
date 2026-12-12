import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Email not confirmed yet? Get a new code", shown after a refused
/// sign-in: an account whose email was never confirmed can't sign in, and
/// the API doesn't say that's why.
class ConfirmEmailLink extends StatelessWidget {
  const ConfirmEmailLink({super.key, this.onTap, this.isLoading = false});

  final VoidCallback? onTap;

  /// The code is being asked for.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    // Wrap moves the link to the next line if a translation is too long.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6.w,
      children: [
        Text(
          t('email_not_confirmed'),
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14.sp),
        ),
        if (isLoading)
          SizedBox.square(
            dimension: 14.w,
            child: const CircularProgressIndicator(strokeWidth: 2),
          )
        else
          GestureDetector(
            onTap: onTap,
            child: Text(
              t('get_new_code'),
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}
