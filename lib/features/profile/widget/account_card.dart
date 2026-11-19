import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../logic/user_cubit/user_cubit.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../../../shared/widgets/pulsing.dart';
import '../../auth/model/user_model.dart';

/// The signed-in partner (GET auth/me): initials, name, email and phone.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<UserCubit>().state;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (state) {
        UserLoaded(:final user) => _Details(user: user),
        UserError() => _LoadError(onRetry: context.read<UserCubit>().load),
        _ => const _Skeleton(),
      },
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final phone = user.phone;
    final detailStyle = TextStyle(
      color: AppColors.textSecondary,
      fontSize: 14.sp,
    );

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 14.h),
      child: Row(
        children: [
          _Avatar(initials: user.initials),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3.h),
                // Isolated so they keep their order inside Arabic text.
                Text(
                  user.email.ltrIsolated,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: detailStyle,
                ),
                if (phone != null && phone.isNotEmpty) ...[
                  SizedBox(height: 2.h),
                  Text(
                    phone.ltrIsolated,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: detailStyle,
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

/// A circle with the partner's initials.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48.w,
      height: 48.w,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.chipBackground,
        shape: BoxShape.circle,
      ),
      child: initials.isEmpty
          ? Icon(Icons.person_outline, color: AppColors.primary, size: 24.w)
          : Text(
              initials,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
              ),
            ),
    );
  }
}

/// Gray pulsing circle and lines while the account loads.
class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.divider,
        borderRadius: BorderRadius.circular(6.r),
      ),
    );

    return Pulsing(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: const BoxDecoration(
                color: AppColors.divider,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 14.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                bar(150.w, 16.h),
                SizedBox(height: 8.h),
                bar(200.w, 12.h),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Your account couldn't be loaded" with Retry, e.g. when offline.
class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: AppColors.textSecondary, size: 24.w),
          SizedBox(width: 14.w),
          Expanded(
            child: Text(
              t('account_load_error'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 15.sp),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(t('retry'))),
        ],
      ),
    );
  }
}
