import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// "Welcome, Amine" and what the store onboarding is for.
class OnboardingHeader extends StatelessWidget {
  const OnboardingHeader({super.key, this.firstName});

  /// Null while the account isn't loaded.
  final String? firstName;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final name = firstName?.trim() ?? '';

    return Column(
      children: [
        Container(
          width: 64.w,
          height: 64.w,
          decoration: const BoxDecoration(
            color: AppColors.chipBackground,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.storefront_rounded,
            color: AppColors.primary,
            size: 32.w,
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          name.isEmpty
              ? t('onboarding_welcome')
              : t('onboarding_welcome_name').replaceAll('{name}', name),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.primary,
            fontSize: 23.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          t('onboarding_subtitle'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16.sp,
            height: 1.45,
          ),
        ),
      ],
    );
  }
}
