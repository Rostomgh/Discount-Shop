import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Remember me" (stay signed in after the app is closed) and
/// "Forgot password?".
class RememberMeRow extends StatelessWidget {
  const RememberMeRow({
    super.key,
    required this.remember,
    required this.onRememberChanged,
    this.onForgotPassword,
  });

  final bool remember;
  final ValueChanged<bool> onRememberChanged;
  final VoidCallback? onForgotPassword;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Both sides are Flexible so long translations get "..." instead
        // of overflowing.
        Flexible(
          child: Semantics(
            checked: remember,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onRememberChanged(!remember),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _CheckBox(checked: remember),
                  SizedBox(width: 9.w),
                  Flexible(
                    child: Text(
                      AppLocalization.translateKey(context, 'remember_me'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.hint, fontSize: 14.sp),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Flexible(
          child: GestureDetector(
            onTap: onForgotPassword,
            child: Text(
              AppLocalization.translateKey(context, 'forgot_password'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CheckBox extends StatelessWidget {
  const _CheckBox({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 15.w,
      height: 15.w,
      decoration: BoxDecoration(
        color: checked ? AppColors.primary : AppColors.white,
        borderRadius: BorderRadius.circular(3.r),
        border: Border.all(
          color: checked ? AppColors.primary : AppColors.hint,
          width: 1.2,
        ),
      ),
      child: checked
          ? Icon(Icons.check, size: 12.w, color: AppColors.white)
          : null,
    );
  }
}
