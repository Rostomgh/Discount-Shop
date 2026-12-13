import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/constant/theme/colors.dart';
import '../../core/extensions/bidi.dart';
import '../../features/profile/model/shop_model.dart';
import '../utils/localization/app_ localization.dart';
import 'fade_slide_in.dart';

/// "Finish setting up your store": the steps the API checks before members
/// can see the store, with a progress bar that fills up. On the store
/// information page and, until members can see the store, on the home tab.
class StoreSetupCard extends StatelessWidget {
  const StoreSetupCard({
    super.key,
    required this.setup,
    this.subtitle,
    this.onStepTap,
    this.canAddBranch = false,
    this.showDone = true,
  });

  final ShopSetup setup;

  /// Under the title: "Members will find it once these steps are done."
  /// unless told otherwise.
  final String? subtitle;

  /// Called with a missing step (e.g. "public_phone") when it's tapped;
  /// null when nothing can be changed.
  final ValueChanged<String>? onStepTap;

  /// The partner manages branches: the "active branch" step can be tapped.
  final bool canAddBranch;

  /// Lists the steps already done too, checked. The home tab lists only
  /// what is left (the progress bar still counts them all).
  final bool showDone;

  static const _labels = {
    'name': 'store_name',
    'business_category_id': 'business_category',
    'public_phone': 'public_phone',
    'active_branch': 'setup_active_branch',
  };

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    const steps = ShopSetup.steps;
    final done = steps.where((step) => !setup.missing.contains(step)).length;

    return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: const BoxDecoration(
                  color: AppColors.chipBackground,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.rocket_launch_outlined,
                  color: AppColors.primary,
                  size: 20.w,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('setup_title'),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      subtitle ?? t('setup_subtitle'),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.sp,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '$done/${steps.length}'.ltrIsolated,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          // Fills up from empty when the card appears.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: done / steps.length),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: LinearProgressIndicator(
                value: value,
                // 0 on the first frame Android can draw before the screen
                // has a size, which the indicator refuses.
                minHeight: 8.h > 0 ? 8.h : null,
                color: AppColors.primary,
                backgroundColor: AppColors.chipBackground,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          for (final (i, step)
              in steps
                  .where((step) => showDone || setup.missing.contains(step))
                  .indexed)
            FadeSlideIn(
              delay: Duration(milliseconds: 250 + 80 * i),
              child: _StepRow(
                label: t(_labels[step] ?? step),
                done: !setup.missing.contains(step),
                onTap:
                    setup.missing.contains(step) &&
                        (step != 'active_branch' || canAddBranch)
                    ? onStepTap == null
                          ? null
                          : () => onStepTap!(step)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

/// A check circle, the step and, when it can be done here, a chevron.
class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.done, this.onTap});

  final String label;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 2.w),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 22.w,
              height: 22.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? AppColors.success : Colors.transparent,
                border: Border.all(
                  color: done ? AppColors.success : AppColors.hint,
                  width: 1.6,
                ),
              ),
              child: done
                  ? Icon(Icons.check, color: AppColors.white, size: 14.w)
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: done ? AppColors.textSecondary : AppColors.textPrimary,
                  fontSize: 15.sp,
                  fontWeight: done ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            if (onTap != null)
              Icon(Icons.chevron_right, color: AppColors.icon, size: 22.w),
          ],
        ),
      ),
    );
  }
}
