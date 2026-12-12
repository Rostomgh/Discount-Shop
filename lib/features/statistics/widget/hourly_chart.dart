import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../shared/utils/localization/app_ localization.dart';

/// The transactions of each hour of the day as 24 bars, from 0:00 on the
/// left; the busiest hours ([peakHours]) are blue.
class HourlyChart extends StatelessWidget {
  const HourlyChart({
    super.key,
    required this.hourly,
    this.peakHours = const [],
  });

  /// Transactions started at each hour, from 0:00.
  final List<int> hourly;
  final List<int> peakHours;

  static String hour(int hour) =>
      '${hour.toString().padLeft(2, '0')}:00'.ltrIsolated;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final most = hourly.fold(0, max);
    final height = 120.h;
    final peaks = peakHours.isEmpty
        ? null
        : t('peak_hours').replaceAll('{hours}', peakHours.map(hour).join(', '));

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('busiest_hours'),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (peaks != null) ...[
            SizedBox(height: 4.h),
            Text(
              peaks,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp),
            ),
          ],
          SizedBox(height: 16.h),
          // Hours read from left to right in every language, like a clock.
          ExcludeSemantics(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                children: [
                  SizedBox(
                    height: height,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (var h = 0; h < hourly.length; h++)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(horizontal: 1.5.w),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(
                                  begin: 0,
                                  end: most == 0
                                      ? 0
                                      : max(
                                          hourly[h] / most * height,
                                          hourly[h] > 0 ? 3.h : 0,
                                        ),
                                ),
                                duration: const Duration(milliseconds: 700),
                                curve: Curves.easeOutCubic,
                                builder: (_, value, _) => Container(
                                  height: value,
                                  decoration: BoxDecoration(
                                    color: peakHours.contains(h)
                                        ? AppColors.primary
                                        : AppColors.primary.withValues(
                                            alpha: 0.25,
                                          ),
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(4.r),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Container(height: 1, color: AppColors.divider),
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      for (var h = 0; h < hourly.length; h++)
                        Expanded(
                          child: h % 6 == 0
                              ? Text(
                                  '$h',
                                  softWrap: false,
                                  overflow: TextOverflow.visible,
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 11.sp,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
