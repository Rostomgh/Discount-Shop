import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constant/enums.dart';
import '../../../core/constant/theme/colors.dart';
import '../../../core/extensions/bidi.dart';
import '../../../core/extensions/price.dart';
import '../../../shared/utils/localization/app_ localization.dart';
import '../model/statistics_model.dart';

/// One discount (or branch) of the comparison: its rank, name and
/// transactions, a bar against the most used one ([most] transactions),
/// then its members and the discounts it gave.
class BreakdownRow extends StatelessWidget {
  const BreakdownRow({
    super.key,
    required this.row,
    required this.group,
    required this.rank,
    required this.most,
  });

  final StatisticsRowModel row;
  final StatisticsGroup group;
  final int rank;
  final int most;

  @override
  Widget build(BuildContext context) {
    String t(String key) => AppLocalization.translateKey(context, key);
    final figures = row.figures;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.chipBackground,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$rank'.ltrIsolated,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  row.name ??
                      t(switch (group) {
                        StatisticsGroup.offer => 'deleted_discount',
                        StatisticsGroup.branch => 'deleted_branch',
                      }),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '${figures.transactions}'.ltrIsolated,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: LinearProgressIndicator(
              value: most == 0 ? 0 : figures.transactions / most,
              minHeight: 5.h,
              backgroundColor: AppColors.divider,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            t('breakdown_figures')
                .replaceAll('{members}', '${figures.uniqueMembers}'.ltrIsolated)
                .replaceAll(
                  '{discount}',
                  '${figures.totalDiscountMinor.fromMinor.asPrice} '
                      '${t('currency')}',
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12.sp),
          ),
        ],
      ),
    );
  }
}
